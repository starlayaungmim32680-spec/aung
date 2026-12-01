import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'app_config.dart';
import 'notification_service.dart';
import 'call_kit_service.dart';
import 'chat_delivery_service.dart';
import 'network_service.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/account_closed.dart';
import 'screens/app_update.dart';
import 'screens/video_preload_cache.dart' show LaunchVideo;
import 'screens/window_tile.dart' show WatchedVideos;
import 'screens/new_password_screen.dart' show AuthLinks;
import 'screens/home_screen.dart' show flyRouteObserver;
import 'screens/sky_pass.dart' show saveMyTimezoneOffset;

// Handles an incoming-call push while the app is backgrounded or fully
// closed. Must be a top-level function (not a class method/closure) and
// keep this exact @pragma - that's what lets Android launch a fresh,
// isolated Dart engine just to run this, without opening the rest of the
// app. This isolate hasn't run the rest of main() first, so it needs its
// own Firebase.initializeApp() call before touching any Firebase API.
//
// Shows the call through CallKitService - Android's own native calling
// system (Telecom/ConnectionService) - instead of a plain notification.
// Because it's a real Android call (not just a notification asking to be
// noticed), the OS itself handles waking the screen and ringing, the
// same way WhatsApp/Messenger's calls do, rather than Fly having to
// convince Android to treat a notification as urgent enough to do that.
//
// Also handles 'call_cancelled' (sent when the caller hangs up before this
// person answers - see call_push_service.dart's sendCallCancelledPush):
// stops the native ringing screen. That's the only thing that can stop it
// when Fly was swiped away, since no Firestore listener is running then.
// No Firebase setup is needed for that - it's a purely local CallKit call.
//
// And 'chat_message' (1 Oct 2026, see call_push_service.dart's
// sendChatPush): shows the message notification and marks the message
// "Delivered" - so both work even when Fly is fully closed. When Fly is
// open, the push still arrives but this handler doesn't run (Android only
// calls it while Fly isn't in the foreground), and MainNavigationScreen's
// own listener shows the in-app alert instead.
//
// And 'friend_request' / 'friend_accept' (4 Oct 2026, the Worker's
// /friend-push): shows a friend notification; tapping it opens Friend
// Requests or the new friend's profile (NotificationService.pendingFriend).
//
// And 'activity' (11 Oct 2026, the Worker's /activity-push): a new comment
// on my video or a reply in my comment thread; tapping it opens that
// video with the comment spotlighted (NotificationService.pendingPost).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final String? type = message.data['type'] as String?;
  // Push diagnostics (Wallet -> Push notifications).
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.recordPushDebug('received (background): $type');
  if (type == 'activity') {
    WidgetsFlutterBinding.ensureInitialized();
    String d(String k) => message.data[k] as String? ?? '';
    await NotificationService.showActivityNotification(
      kind: d('kind'),
      senderId: d('senderId'),
      senderName: d('senderName').isEmpty ? 'Someone' : d('senderName'),
      senderPhoto: d('senderPhoto'),
      text: d('text'),
      postId: d('postId'),
      commentId: d('commentId'),
      replyKind: d('replyKind'),
      commentText: d('commentText'),
    );
    return;
  }
  if (type == 'friend_request' || type == 'friend_accept') {
    WidgetsFlutterBinding.ensureInitialized();
    await NotificationService.showFriendNotification(
      kind: message.data['type'] as String? ?? '',
      senderId: message.data['senderId'] as String? ?? '',
      senderName: message.data['senderName'] as String? ?? 'Someone',
      senderPhoto: message.data['senderPhoto'] as String? ?? '',
    );
    return;
  }
  if (type == 'call_cancelled') {
    WidgetsFlutterBinding.ensureInitialized();
    await CallKitService.dismissIncomingCall(
      message.data['roomName'] as String? ?? '',
    );
    return;
  }
  if (type == 'chat_message') {
    WidgetsFlutterBinding.ensureInitialized();
    final String chatId = message.data['chatId'] as String? ?? '';
    await NotificationService.showMessageNotification(
      title: message.data['senderName'] as String? ?? 'New message',
      body: message.data['text'] as String? ?? '',
      chatId: chatId,
      senderId: message.data['senderId'] as String?,
      senderPhoto: message.data['senderPhoto'] as String?,
    );
    if (chatId.isNotEmpty) {
      try {
        await Firebase.initializeApp(options: AppConfig.firebaseOptions);
        await ChatDeliveryService.markChatDelivered(chatId);
      } catch (_) {}
    }
    return;
  }
  if (type != 'incoming_call') return;
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: AppConfig.firebaseOptions);
  await CallKitService.showIncomingCall(
    roomName: message.data['roomName'] as String? ?? '',
    callerName: message.data['callerName'] as String? ?? 'Someone',
    callerPhoto: message.data['callerPhoto'] as String? ?? '',
    isVideo: message.data['isVideo'] == 'true',
  );
}

// A push that arrives while Fly's process is still alive (11 Oct 2026).
//
// firebase_messaging hands a push to the BACKGROUND handler above only
// when Android says Fly is not in the foreground. Fly's "You're online"
// foreground service (PresenceForegroundService) keeps the process alive
// and in the foreground priority class even after Fly is swiped away or
// sent to the background, so on some phones (seen on vivo) every push
// was delivered HERE instead - to onMessage, which nothing listened to -
// and silently dropped. Now a comment / reply push that lands here is
// shown as a phone notification unless Fly is really on screen (then the
// in-app 🔔 list is enough, like Messenger).
void _onPushWhileProcessAlive(RemoteMessage message) {
  final AppLifecycleState? state = WidgetsBinding.instance.lifecycleState;
  NotificationService.recordPushDebug(
      'received (app alive, ${state?.name}): ${message.data['type']}');
  if (message.data['type'] != 'activity') return;
  if (state == AppLifecycleState.resumed) return;
  String d(String k) => message.data[k] as String? ?? '';
  NotificationService.showActivityNotification(
    kind: d('kind'),
    senderId: d('senderId'),
    senderName: d('senderName').isEmpty ? 'Someone' : d('senderName'),
    senderPhoto: d('senderPhoto'),
    text: d('text'),
    postId: d('postId'),
    commentId: d('commentId'),
    replyKind: d('replyKind'),
    commentText: d('commentText'),
  );
}

final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

// 2 Dec 2026 (B1): see AuthGate.ensureUserDoc. Runs for every sign-in,
// whatever screen the app is on.
StreamSubscription<User?>? _signInSub;
void _watchSignIns() {
  _signInSub ??= FirebaseAuth.instance.authStateChanges().listen((User? u) {
    if (u == null) return;
    AuthGate.ensureUserDoc(u);
    NotificationService.registerAndSaveToken();
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 20 Nov 2026 (Instant Start): start loading the video that was at the
  // top of Home last time NOW, in parallel with Firebase, sign-in and the
  // feed, so it can play the moment Home appears (video_preload_cache.dart).
  LaunchVideo.warmUp();
  // prod = aung-1756e, dev = fly-dev (app_config.dart).
  await Firebase.initializeApp(options: AppConfig.firebaseOptions);
  // 21 Nov 2026 (Fly Mix): load the videos I already watched (kept on
  // the phone) so Home can put unseen videos first (window_tile.dart).
  WatchedVideos.warmUp();
  // Firestore already caches reads and queues writes locally on
  // Android/iOS by default - this just makes that explicit and raises the
  // cache limit past its default 40MB, so a longer scroll through the
  // feed or chat history stays available (read-only) when the connection
  // drops, instead of the oldest of it quietly getting evicted first.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  FirebaseMessaging.onMessage.listen(_onPushWhileProcessAlive);
  CallKitService.navigatorKey = _navigatorKey;
  // Registered once, here, so it's ready to catch an Accept/Decline tap
  // even if the app is cold-starting because of that exact tap.
  CallKitService.initListener();
  runApp(const FlyApp());
  // 2 Dec 2026 (B1): profile doc + push token for EVERY sign-in, also a
  // Sign up after Sign out (that path no longer passes AuthGate).
  _watchSignIns();
  // 6 Nov 2026: the password-reset email link opens Fly's own "New
  // password" screen (screens/new_password_screen.dart).
  AuthLinks.init(_navigatorKey);
  // Notification permission setup doesn't need to finish before the user
  // sees a screen - running it after runApp() (instead of awaiting it
  // first) shaves the delay off every app launch.
  NotificationService.init();
  // Same reasoning as above: starts monitoring network quality right
  // away, but doesn't block the first frame from showing.
  NetworkService.instance.init();
}

class FlyApp extends StatelessWidget {
  const FlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fly',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      // The test app wears a red "DEV" ribbon so it's never mistaken for
      // the real one (app_config.dart).
      // 2 Nov 2026: the force-update check covers every screen, the login
      // screen too (screens/app_update.dart).
      builder: (context, child) {
        final Widget app = AppUpdateGate(
          navigatorKey: _navigatorKey,
          child: child ?? const SizedBox.shrink(),
        );
        return AppConfig.isDev
            ? Banner(
                message: 'DEV',
                location: BannerLocation.topEnd,
                color: Colors.red,
                child: app,
              )
            : app;
      },
      // Lets a playing video know when another screen is pushed on top
      // of it, so it can pause instead of playing on in the background.
      navigatorObservers: [flyRouteObserver],
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.redAccent,
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// Checks if a user is already logged in and skips the login screen if so
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  // Makes sure the logged-in user has a document in the users collection
  // so they appear in the chat user list
  // 2 Dec 2026 (B1 test): right after Sign up this runs in the same moment
  // the account is created - Firestore may not have the new sign-in yet,
  // so the read/write is refused and (fire-and-forget) the error was lost:
  // the account then had NO name and NO tzOffsetMin (seen on DEV,
  // n4M9...). Now: wait for the sign-in token first, and retry a few times.
  //
  // 2 Dec 2026 (B1 test, real cause): after Settings -> Sign out the app
  // goes to LoginScreen with pushAndRemoveUntil, which REMOVES this
  // AuthGate. A Sign up after that never came back here, so this never ran
  // (no name, no tzOffsetMin, no fcmToken = no call / chat pushes) until
  // the app was fully restarted. Now main() also runs it from its own
  // authStateChanges listener (see _watchSignIns), and it runs at most
  // once at a time per account.
  static String? _ensuringUid;
  static String? _ensuredUid;

  static Future<void> ensureUserDoc(User user) async {
    if (_ensuringUid == user.uid || _ensuredUid == user.uid) return;
    _ensuringUid = user.uid;
    try {
      await _ensureUserDocRetry(user);
    } finally {
      if (_ensuringUid == user.uid) _ensuringUid = null;
    }
  }

  static Future<void> _ensureUserDocRetry(User user) async {
    for (int attempt = 0; attempt < 4; attempt++) {
      try {
        await user.getIdToken();
        await _ensureUserDocOnce(user);
        _ensuredUid = user.uid;
        return;
      } catch (e) {
        debugPrint('ensureUserDoc try ${attempt + 1} failed: $e');
        await Future<void>.delayed(Duration(seconds: 2 * (attempt + 1)));
        if (FirebaseAuth.instance.currentUser?.uid != user.uid) return;
      }
    }
  }

  static Future<void> _ensureUserDocOnce(User user) async {
    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final doc = await docRef.get();
    final String? savedName = (doc.data()?['displayName'] as String?)?.trim();
    if (!doc.exists || savedName == null || savedName.isEmpty) {
      // 2 Dec 2026 (B1): the first name is "flyer" + 6 random digits
      // (TikTok-style "user123456"). Before, it was the start of the email
      // address, so anyone could almost guess the email. People change it
      // in Edit profile, where the full check (ModerationService) runs.
      // No 'email' field any more: every signed-in user can read users/{uid}.
      // Also when the doc EXISTS but has no name: Sign up writes the Terms
      // fields first (signup_screen.dart), so the doc is already there when
      // this runs - before, a brand-new account got NO displayName at all
      // and Edit profile then offered the email's first part as the name.
      // merge: true so the Terms fields (termsVersion) are never wiped.
      final int digits = 100000 + math.Random().nextInt(900000);
      await docRef.set({
        'displayName': 'flyer$digits',
        if (!doc.exists || doc.data()?['photoUrl'] == null) 'photoUrl': '',
        'tzOffsetMin': DateTime.now().timeZoneOffset.inMinutes,
      }, SetOptions(merge: true));
    } else {
      // 7 Nov 2026 (Sky Pass): keep my time zone fresh (travel, summer
      // time) so my profile can show my sky to others later.
      await saveMyTimezoneOffset(user.uid, current: doc.data());
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            ),
          );
        }

        if (snapshot.hasData) {
          // User is logged in - make sure their profile doc exists, and
          // this device is registered to receive incoming-call pushes.
          // Call-related permissions are intentionally NOT requested here
          // - they're requested only when a call actually starts (see
          // CallKitService.showIncomingCall / the outgoing-call flow), so
          // opening the app never itself triggers a permission prompt.
          AuthGate.ensureUserDoc(snapshot.data!);
          NotificationService.registerAndSaveToken();
          // 1 Nov 2026: a permanently closed account (child safety) sees
          // only the "account closed" screen - see account_closed.dart.
          return AccountClosedGate(
            key: ValueKey<String>(snapshot.data!.uid),
            child: const MainNavigationScreen(),
          );
        }

        // No user logged in - show login screen
        return const LoginScreen();
      },
    );
  }
}
