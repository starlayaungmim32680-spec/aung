import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'media_utils.dart';
import 'wallet_screen.dart';
import 'settings_screen.dart';
import 'saved_videos_screen.dart';
import 'video_call_screen.dart' show kTokenServerUrl;
import 'worker_auth.dart';
import 'moderation_service.dart';
import 'password_reset.dart';
import 'sky_pass.dart';
import 'pass_scanner_screen.dart' show openPassScanner;
import '../app_config.dart';
import 'window_tile.dart';
import 'video_upload_service.dart' show isDeadVideoUrl;

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Asks the Worker's /delete-my-media to delete my files on Bunny, in
  // rounds (it deletes up to 40 per call) until it says done - at most 25
  // rounds / about a minute, then Delete account just goes on.
  Future<void> _deleteMyBunnyMedia() async {
    int videoOffset = 0;
    final DateTime giveUpAt = DateTime.now().add(const Duration(seconds: 60));
    for (int round = 0; round < 25; round++) {
      if (DateTime.now().isAfter(giveUpAt)) return;
      try {
        final http.Response res = await http
            .post(
              Uri.parse('$kTokenServerUrl/delete-my-media'),
              headers: {
                ...await workerAuthHeaders(),
                'Content-Type': 'application/json',
              },
              body: jsonEncode({'videoOffset': videoOffset}),
            )
            .timeout(const Duration(seconds: 20));
        if (res.statusCode != 200) return;
        final Object? body = jsonDecode(res.body);
        if (body is! Map || body['done'] == true) return;
        final Object? next = body['videoOffset'];
        final int nextOffset = next is num ? next.toInt() : videoOffset;
        // Nothing deleted this round = stuck; don't loop for nothing.
        final Object? dv = body['deletedVideos'];
        final Object? df = body['deletedFiles'];
        if ((dv is num ? dv : 0) == 0 && (df is num ? df : 0) == 0) return;
        videoOffset = nextOffset;
      } catch (_) {
        return;
      }
    }
  }

  // Deletes the signed-in user's account, as required by Google Play policy
  // (an app that supports account creation must offer in-app account
  // deletion). Firebase requires a *recent* sign-in before it will allow
  // deleting the Auth account itself, so this re-authenticates with the
  // user's password first.
  //
  // Best-effort data cleanup: deletes the user's own posts, reposts,
  // stories, live-stream doc and profile document, pulls their shared
  // sounds out of the sounds library, and removes them from the follower
  // lists of everyone they followed. Subcollections under those documents
  // (comments, likes, views, followers/following, etc.) are not
  // individually deleted - Firestore doesn't cascade-delete subcollections,
  // and doing so client-side for every collection would need a Cloud
  // Function (Blaze). Once the parent documents above are gone, that
  // orphaned data is no longer reachable through the app.
  Future<void> _confirmDeleteAccount(BuildContext context) async {
    // Step 1: make it deliberate - the delete button only unlocks once the
    // person has typed DELETE, so a stray tap can never start this.
    final TextEditingController confirmController = TextEditingController();
    // Only the letters count: some phone keyboards add spaces, dots,
    // invisible characters or change the case while typing, and those
    // should not stop someone who really typed DELETE.
    bool typedDelete(String text) =>
        text.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '') == 'DELETE';
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Delete your account?',
            style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This permanently deletes your account and everything you '
                'uploaded: videos, photos, stories, chat photos, voice '
                'messages, reposts and shared sounds. This cannot be undone.',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 14),
              const Text(
                'Type DELETE to confirm:',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
              TextField(
                controller: confirmController,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                keyboardType: TextInputType.visiblePassword,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'DELETE',
                  hintStyle: TextStyle(color: Colors.white24),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          // Rebuilds on every change of the controller itself (not only on
          // onChanged), so the button unlocks reliably on every keyboard.
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: confirmController,
            builder: (_, value, __) {
              final bool ok = typedDelete(value.text);
              return TextButton(
                onPressed: ok ? () => Navigator.pop(ctx, true) : null,
                child: Text('Delete my account',
                    style: TextStyle(
                        color: ok
                            ? Colors.redAccent
                            : Colors.redAccent.withValues(alpha: 0.35))),
              );
            },
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return;

    // Step 2: Firebase requires a recent login before it allows deleting
    // the Auth account - ask for the password to reauthenticate. Someone
    // who has forgotten it gets a reset link emailed to the account's own
    // address, so they can still delete - but only by proving they own
    // that email (someone who merely picked up an unlocked phone can't).
    final TextEditingController passwordController = TextEditingController();
    // Hidden by default; the eye button lets the person check what they
    // typed before confirming.
    bool hidePassword = true;
    final String? password = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text('Confirm your password',
              style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: passwordController,
                  obscureText: hidePassword,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Password',
                    hintStyle: const TextStyle(color: Colors.grey),
                    suffixIcon: IconButton(
                      tooltip: hidePassword ? 'Show password' : 'Hide password',
                      icon: Icon(
                        hidePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.white54,
                      ),
                      onPressed: () =>
                          setDialogState(() => hidePassword = !hidePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(ctx, null);
                      _sendDeleteAccountPasswordReset(context, user.email!);
                    },
                    child: const Text('Forgot password?',
                        style:
                            TextStyle(color: Color(0xFF35E1F2), fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, passwordController.text),
              child: const Text('Confirm',
                  style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        ),
      ),
    );
    if (password == null || password.isEmpty || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const Center(child: CircularProgressIndicator(color: Colors.white)),
    );

    try {
      final credential =
          EmailAuthProvider.credential(email: user.email!, password: password);
      await user.reauthenticateWithCredential(credential);

      final firestore = FirebaseFirestore.instance;
      final uid = user.uid;

      // 2 Dec 2026 (bug B7): if the phone lost its connection half-way,
      // the account stayed alive with its videos already deleted on Bunny
      // ("Couldn't load" posts in everyone's feed) and nothing said so.
      // Now: (1) my posts are HIDDEN first (audience 'only_me', one batch
      // write) and my reposts / live doc removed - before any file is
      // deleted; (2) posts and stories are deleted in batches (fewer round
      // trips, quicker); (3) every step can safely run again, and a failure
      // says "tap Delete account again to finish" instead of a raw error.
      final ownPosts = await firestore
          .collection('posts')
          .where('userId', isEqualTo: uid)
          .get();
      await _batchedWrites(
        firestore,
        ownPosts.docs
            .where((d) => (d.data()['audience'] as String?) != 'only_me')
            .map((d) => d.reference),
        (WriteBatch b, DocumentReference ref) =>
            b.update(ref, {'audience': 'only_me'}),
      );
      final ownReposts = await firestore
          .collection('reposts')
          .where('sharedBy', isEqualTo: uid)
          .get();
      await _batchedWrites(
        firestore,
        ownReposts.docs.map((d) => d.reference),
        (WriteBatch b, DocumentReference ref) => b.delete(ref),
      );
      // A live stream left marked as live would keep showing up.
      try {
        await firestore.collection('liveStreams').doc(uid).delete();
      } catch (_) {}

      // 2 Nov 2026: my files on Bunny (videos of my posts + stories,
      // profile / story / chat photos, voice notes). Must run BEFORE the
      // post / story docs below are deleted - the Worker reads them to
      // know which videos are mine. Best-effort: Delete account never
      // stops because of this.
      await _deleteMyBunnyMedia();

      // 1 Dec 2026: my watched-videos list (D1 `seen`, W3) - stop sending
      // new ids first, then delete them all on the Worker and on this
      // phone (window_tile.dart). Best-effort, never stops the delete.
      await WatchedVideos.forgetForDeletedAccount();

      // Posts store their owner as `userId` (see upload_screen.dart). This
      // used to query a non-existent `ownerId` field, so a deleted
      // account's videos were silently left behind in everyone's feed.
      // (B7: the list read above, deleted in batches.)
      await _batchedWrites(
        firestore,
        ownPosts.docs.map((d) => d.reference),
        (WriteBatch b, DocumentReference ref) => b.delete(ref),
      );

      // Shared sounds: mark removed (the only change the Firestore rules
      // let an owner make) so they disappear from the sounds library and
      // from story music. Individually best-effort.
      final ownSounds = await firestore
          .collection('sounds')
          .where('ownerId', isEqualTo: uid)
          .get();
      for (final doc in ownSounds.docs) {
        if ((doc.data()['status'] as String?) == 'removed') continue;
        try {
          await doc.reference.update({'status': 'removed'});
        } catch (_) {}
      }

      // Unfollow everyone: remove this user from each followed person's
      // `followers` list (so their follower counts drop) and clear our
      // own `following` list. Best-effort per person.
      final following = await firestore
          .collection('users')
          .doc(uid)
          .collection('following')
          .get();
      for (final doc in following.docs) {
        try {
          await firestore
              .collection('users')
              .doc(doc.id)
              .collection('followers')
              .doc(uid)
              .delete();
          await doc.reference.delete();
        } catch (_) {}
      }

      // Friends, requests, search history, saved list, notifications and
      // blocks (4 Oct 2026) - see _deleteSocialData below.
      await _deleteSocialData(firestore, uid);

      // (B7: live doc and reposts are removed at the start now.)
      final ownStories = await firestore
          .collection('stories')
          .where('userId', isEqualTo: uid)
          .get();
      await _batchedWrites(
        firestore,
        ownStories.docs.map((d) => d.reference),
        (WriteBatch b, DocumentReference ref) => b.delete(ref),
      );

      await firestore.collection('users').doc(uid).delete();

      // Search (Cloudflare D1): with users/{uid} gone, the Worker's
      // /search-sync-me removes my name and my posts from search. Must
      // run BEFORE user.delete() - it needs my sign-in token.
      try {
        await http
            .post(
              Uri.parse('$kTokenServerUrl/search-sync-me'),
              headers: {
                ...await workerAuthHeaders(),
                'Content-Type': 'application/json',
              },
              body: '{}',
            )
            .timeout(const Duration(seconds: 10));
      } catch (_) {}

      await user.delete();

      if (context.mounted) {
        Navigator.pop(context); // close loading dialog
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // close loading dialog
        final String message =
            e.code == 'wrong-password' || e.code == 'invalid-credential'
                ? 'Incorrect password.'
                : 'Could not delete account: ${e.message}';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      // B7: every step can run again - say so plainly.
      debugPrint('delete account failed: $e');
      if (context.mounted) {
        Navigator.pop(context); // close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          duration: Duration(seconds: 8),
          content: Text(
              "Your account isn't fully deleted yet - check your connection "
              'and tap Delete account again to finish.'),
        ));
      }
    }
  }

  // 2 Dec 2026 (B7): one write per doc, committed 400 at a time (a batch
  // holds at most 500) - far fewer round trips than one await per doc.
  static Future<void> _batchedWrites(
    FirebaseFirestore firestore,
    Iterable<DocumentReference> refs,
    void Function(WriteBatch batch, DocumentReference ref) op,
  ) async {
    WriteBatch batch = firestore.batch();
    int n = 0;
    for (final DocumentReference ref in refs) {
      op(batch, ref);
      n++;
      if (n == 400) {
        await batch.commit();
        batch = firestore.batch();
        n = 0;
      }
    }
    if (n > 0) await batch.commit();
  }

  // "Forgot password?" from the delete-account flow: emails a reset link to
  // the signed-in account's own address (never one typed in here), then
  // explains the next step. Same Firebase-hosted reset page as the login
  // screen's Forgot Password.
  Future<void> _sendDeleteAccountPasswordReset(
      BuildContext context, String email) async {
    // 4 Nov 2026: spinner + clear result (Spam hint, "too many tries"...)
    // - see password_reset.dart.
    await sendPasswordResetWithFeedback(
      context,
      email,
      after: 'Set your new password, then come back and choose Delete '
          'account again.',
    );
  }

  // Opens the "Sky Note" composer - a short thought that floats near the
  // profile photo like a little cloud, then fades away after 24 hours.
  // 21 Oct 2026: Share first checks the text (ModerationService); a
  // refused note shows the reason under the field and the sheet stays
  // open so it can be edited.
  Future<void> _editSkyNote(BuildContext context, String? currentText) async {
    final TextEditingController controller =
        TextEditingController(text: currentText ?? '');
    final ValueNotifier<bool> checking = ValueNotifier<bool>(false);
    final ValueNotifier<String?> refusal = ValueNotifier<String?>(null);
    final String? result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "What's floating in your mind?",
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
              const SizedBox(height: 4),
              const Text(
                'Shows near your photo for 24 hours, then fades away on '
                'its own.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                maxLength: 60,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'e.g. feeling excited today \u2601\ufe0f',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white10,
                  counterStyle: const TextStyle(color: Colors.white38),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if ((currentText ?? '').trim().isNotEmpty)
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, ''),
                      child: const Text('Clear',
                          style: TextStyle(color: Colors.redAccent)),
                    ),
                  const Spacer(),
                  ValueListenableBuilder<bool>(
                    valueListenable: checking,
                    builder: (context, busy, _) => ElevatedButton(
                      onPressed: busy
                          ? null
                          : () async {
                              final String text = controller.text.trim();
                              if (text.isEmpty) {
                                Navigator.pop(ctx, '');
                                return;
                              }
                              refusal.value = null;
                              checking.value = true;
                              final ModerationResult check =
                                  await ModerationService.checkText(
                                      text, ModerationKind.skyNote);
                              if (!ctx.mounted) return;
                              checking.value = false;
                              if (!check.ok) {
                                refusal.value = check.message;
                                return;
                              }
                              Navigator.pop(ctx, text);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF35E1E8),
                        foregroundColor: Colors.black,
                      ),
                      child: busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.black54,
                              ),
                            )
                          : const Text('Share'),
                    ),
                  ),
                ],
              ),
              ValueListenableBuilder<String?>(
                valueListenable: refusal,
                builder: (context, message, _) => message == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          message,
                          style: const TextStyle(
                              color: Colors.redAccent, fontSize: 12),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );

    // Disposed once the sheet is fully closed (its widgets are gone).
    Future<void>.delayed(const Duration(seconds: 1), () {
      checking.dispose();
      refusal.dispose();
    });
    if (result == null || !context.mounted) return; // dismissed
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set(
      {
        'skyNoteText': result,
        'skyNoteCreatedAt':
            result.isEmpty ? null : FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  // Confirms and deletes one of the user's own posts
  Future<void> _confirmDelete(BuildContext context, String postId) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title:
            const Text('Delete video?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will permanently remove this video.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('posts')
            .doc(postId)
            .delete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Video deleted')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Delete failed: $e')),
          );
        }
      }
    }
  }

  // Confirms and removes a shared video (repost) from this profile
  Future<void> _confirmRemoveRepost(
    BuildContext context,
    String originalPostId,
    String? uid,
  ) async {
    if (uid == null) return;
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Remove from profile?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will remove the shared video from your profile. It won\'t '
          'delete the original video.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Remove', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('reposts')
            .doc('${uid}_$originalPostId')
            .delete();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Removed from profile')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Remove failed: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: Colors.black,
      // The AppBar takes the top colour of the sky under it (Sky Pass),
      // weather included.
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ValueListenableBuilder<SkyWeatherInfo?>(
          valueListenable: WeatherService.current,
          builder: (context, weather, _) => AppBar(
            backgroundColor:
                skyTopColor(skyPhaseFor(DateTime.now()), weather?.condition),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text('Profile', style: TextStyle(color: Colors.white)),
            actions: [
              IconButton(
                icon: const Text('🪙', style: TextStyle(fontSize: 20)),
                tooltip: 'Wallet',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WalletScreen()),
                ),
              ),
              // Saved videos (the bookmark on each video) - private to me.
              IconButton(
                icon: const Icon(Icons.bookmark_border, color: Colors.white),
                tooltip: 'Saved',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SavedVideosScreen()),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                tooltip: 'Settings',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                color: const Color(0xFF1E1E1E),
                onSelected: (value) {
                  if (value == 'delete') _confirmDeleteAccount(context);
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete account',
                        style: TextStyle(color: Colors.redAccent)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      // Listen to this user's profile document (name + photo)
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user?.uid)
            .snapshots(),
        builder: (context, profileSnapshot) {
          final Map<String, dynamic>? profile =
              profileSnapshot.data?.data() as Map<String, dynamic>?;

          // Use the saved name. 2 Dec 2026 (B1): never the email's first
          // part any more - it was also the starting text of Edit profile,
          // so one tap on Save made it public. main.dart gives every
          // account a "flyer123456" name, so this fallback is rare.
          final String displayName =
              (profile?['displayName'] as String?)?.trim().isNotEmpty == true
                  ? profile!['displayName']
                  : 'Fly user';
          final String? photoUrl = profile?['photoUrl'] as String?;
          final String? skyNoteText = profile?['skyNoteText'] as String?;
          final DateTime? skyNoteCreatedAt =
              (profile?['skyNoteCreatedAt'] as Timestamp?)?.toDate();

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('posts')
                .where('userId', isEqualTo: user?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('reposts')
                    .where('sharedBy', isEqualTo: user?.uid)
                    .snapshots(),
                builder: (context, repostSnapshot) {
                  // 1 Dec 2026: old Cloudinary videos cannot play - left
                  // out (isDeadVideoUrl), the same as UserVideoFeedScreen,
                  // so a tapped index still matches.
                  final ownDocs = (snapshot.data?.docs ?? [])
                      .where((d) => !isDeadVideoUrl(
                          (d.data() as Map<String, dynamic>)['videoUrl']))
                      .toList();
                  final repostDocs = (repostSnapshot.data?.docs ?? [])
                      .where((d) => !isDeadVideoUrl(
                          (d.data() as Map<String, dynamic>)['videoUrl']))
                      .toList();
                  final int postCount = ownDocs.length;

                  // Combined grid: own uploads + videos this user shared
                  // (reposts), newest first, so shared videos show up on
                  // the profile for others to see too.
                  final List<_ProfileGridItem> gridItems = [
                    for (int i = 0; i < ownDocs.length; i++)
                      _ProfileGridItem.own(ownDocs[i], i),
                    for (final d in repostDocs) _ProfileGridItem.repost(d),
                  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

                  final bool isLoading = snapshot.connectionState ==
                          ConnectionState.waiting ||
                      repostSnapshot.connectionState == ConnectionState.waiting;

                  // "Fly Memories": if any of this user's own videos were
                  // posted on this same month+day in a past year, surface
                  // the oldest such match as a small on-this-day card, the
                  // same idea as Facebook's "On This Day".
                  final DateTime today = DateTime.now();
                  QueryDocumentSnapshot? memoryDoc;
                  int memoryYearsAgo = 0;
                  for (final doc in ownDocs) {
                    final data = doc.data() as Map<String, dynamic>;
                    final DateTime? created =
                        (data['createdAt'] as Timestamp?)?.toDate();
                    if (created == null) continue;
                    if (created.month == today.month &&
                        created.day == today.day &&
                        created.year < today.year) {
                      final int yearsAgo = today.year - created.year;
                      if (memoryDoc == null || yearsAgo > memoryYearsAgo) {
                        memoryDoc = doc;
                        memoryYearsAgo = yearsAgo;
                      }
                    }
                  }

                  return CustomScrollView(
                    slivers: [
                      // 7 Nov 2026 - Sky Pass: live sky (my phone's
                      // time), my Sky Note as a cloud, and my Fly Pass.
                      SliverToBoxAdapter(
                        child: SkyPassHeader(
                          showWeather: true,
                          thought: ThoughtCloud(
                            text: skyNoteText,
                            createdAt: skyNoteCreatedAt,
                            onTap: () => _editSkyNote(context, skyNoteText),
                          ),
                          pass: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('users')
                                .doc(user?.uid ?? 'none')
                                .collection('followers')
                                .snapshots(),
                            builder: (context, followersSnap) {
                              return StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(user?.uid ?? 'none')
                                    .collection('following')
                                    .snapshots(),
                                builder: (context, followingSnap) {
                                  return FlyPassCard(
                                    uid: user?.uid ?? '',
                                    name: displayName,
                                    photoUrl: photoUrl,
                                    flyingSince: user?.metadata.creationTime,
                                    posts: postCount,
                                    followers:
                                        followersSnap.data?.docs.length ?? 0,
                                    following:
                                        followingSnap.data?.docs.length ?? 0,
                                    // Phase 2: real QR = my profile link,
                                    // and Share (picture of my pass).
                                    qrData: user == null
                                        ? null
                                        : AppConfig.profileLink(user.uid),
                                    onScan: () => openPassScanner(context),
                                    onShare: user == null
                                        ? null
                                        : () => showFlyPassShareSheet(
                                              context,
                                              uid: user.uid,
                                              name: displayName,
                                              photoUrl: photoUrl,
                                              flyingSince:
                                                  user.metadata.creationTime,
                                              posts: postCount,
                                              followers: followersSnap
                                                      .data?.docs.length ??
                                                  0,
                                              following: followingSnap
                                                      .data?.docs.length ??
                                                  0,
                                            ),
                                    onEdit: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              EditProfileScreen(
                                            // 2 Dec 2026 (B1): the SAVED
                                            // name only - never the "Fly
                                            // user" placeholder (one Save
                                            // made it the real name).
                                            currentName:
                                                (profile?['displayName']
                                                            as String?)
                                                        ?.trim() ??
                                                    '',
                                            currentPhotoUrl: photoUrl,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      if (memoryDoc != null)
                        SliverToBoxAdapter(
                          child: _MemoryBanner(
                            videoUrl: (memoryDoc.data()
                                    as Map<String, dynamic>)['videoUrl'] ??
                                '',
                            yearsAgo: memoryYearsAgo,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => UserVideoFeedScreen(
                                    userId: user?.uid ?? '',
                                    initialIndex: ownDocs.indexOf(memoryDoc!),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      if (isLoading)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                                color: Colors.redAccent),
                          ),
                        )
                      else if (gridItems.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.videocam_off_outlined,
                                    color: Colors.grey[700], size: 56),
                                const SizedBox(height: 12),
                                Text(
                                  'No posts yet',
                                  style: TextStyle(
                                      color: Colors.grey[600], fontSize: 15),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.66,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final item = gridItems[index];
                                return GestureDetector(
                                  onTap: () {
                                    if (item.isRepost) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => SingleVideoScreen(
                                            postId: item.postId,
                                            userId: item.originalUserId,
                                            videoUrl: item.videoUrl,
                                            caption: item.caption,
                                            userEmail: item.userEmail,
                                            videoType: item.videoType,
                                            repostNote: item.note,
                                            repostByName: item.sharedByName,
                                            repostByUserId: item.sharedByUserId,
                                            repostByPhoto: item.sharedByPhoto,
                                          ),
                                        ),
                                      );
                                    } else {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => UserVideoFeedScreen(
                                            userId: user?.uid ?? '',
                                            initialIndex: item.ownIndex,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  onLongPress: () => item.isRepost
                                      ? _confirmRemoveRepost(
                                          context, item.postId, user?.uid)
                                      : _confirmDelete(context, item.postId),
                                  child: _VideoThumbnail(
                                    videoUrl: item.videoUrl,
                                    caption: item.caption,
                                    postId: item.postId,
                                    isRepost: item.isRepost,
                                  ),
                                );
                              },
                              childCount: gridItems.length,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// One tile in the profile grid: either the user's own upload, or a video
// they shared (repost). originalUserId/postId always point at the actual
// video/post so likes, comments, and views stay attributed to the original.
// "Sky Note" bubble: a short thought that gently drifts up and down near
// the profile photo like a little cloud, instead of a plain permanent bio
// line - Fly's own spin on a status, tied to the app's flying/sky theme.
// Empty or older than 24 hours, it shows a soft invite to share one
// instead.
class SkyNoteBubble extends StatefulWidget {
  final String? text;
  final DateTime? createdAt;
  // Null when this bubble is just being viewed on someone else's profile
  // (read-only) - editing only happens on your own profile.
  final VoidCallback? onTap;

  const SkyNoteBubble({
    super.key,
    required this.text,
    required this.createdAt,
    this.onTap,
  });

  @override
  State<SkyNoteBubble> createState() => _SkyNoteBubbleState();
}

class _SkyNoteBubbleState extends State<SkyNoteBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLive {
    final String? text = widget.text;
    final DateTime? createdAt = widget.createdAt;
    if (text == null || text.trim().isEmpty || createdAt == null) {
      return false;
    }
    return DateTime.now().difference(createdAt) < const Duration(hours: 24);
  }

  @override
  Widget build(BuildContext context) {
    final bool isLive = _isLive;
    // On someone else's profile (no onTap given), an expired/empty note
    // just means nothing shows at all - the "share a thought" invite is
    // only for the profile's own owner.
    if (!isLive && widget.onTap == null) {
      return const SizedBox.shrink();
    }
    final Widget bubble = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double dy = 3 * (_controller.value - 0.5);
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: Container(
        constraints: const BoxConstraints(maxWidth: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isLive
                ? const Color(0xFF35E1E8).withValues(alpha: 0.6)
                : Colors.white24,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_outlined,
              size: 15,
              color: isLive ? const Color(0xFF35E1E8) : Colors.white54,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                isLive ? widget.text!.trim() : 'Share a thought',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isLive ? Colors.white : Colors.white54,
                  fontSize: 12,
                  fontStyle: isLive ? FontStyle.normal : FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (widget.onTap == null) return bubble;
    return GestureDetector(onTap: widget.onTap, child: bubble);
  }
}

class _ProfileGridItem {
  final String postId;
  final String videoUrl;
  final String caption;
  final String videoType;
  final String userEmail;
  final String originalUserId;
  final bool isRepost;
  final DateTime createdAt;
  final int ownIndex;
  final String? note;
  final String? sharedByName;
  final String? sharedByUserId;
  final String? sharedByPhoto;

  _ProfileGridItem.own(QueryDocumentSnapshot doc, int index)
      : postId = doc.id,
        videoUrl = (doc.data() as Map<String, dynamic>)['videoUrl'] ?? '',
        caption = (doc.data() as Map<String, dynamic>)['caption'] ?? '',
        videoType =
            (doc.data() as Map<String, dynamic>)['videoType'] ?? 'short',
        userEmail = (doc.data() as Map<String, dynamic>)['userEmail'] ?? '',
        originalUserId = (doc.data() as Map<String, dynamic>)['userId'] ?? '',
        isRepost = false,
        createdAt =
            ((doc.data() as Map<String, dynamic>)['createdAt'] as Timestamp?)
                    ?.toDate() ??
                DateTime.now(),
        ownIndex = index,
        note = null,
        sharedByName = null,
        sharedByUserId = null,
        sharedByPhoto = null;

  _ProfileGridItem.repost(QueryDocumentSnapshot doc)
      : postId = (doc.data() as Map<String, dynamic>)['originalPostId'] ?? '',
        videoUrl = (doc.data() as Map<String, dynamic>)['videoUrl'] ?? '',
        caption = (doc.data() as Map<String, dynamic>)['caption'] ?? '',
        videoType =
            (doc.data() as Map<String, dynamic>)['videoType'] ?? 'short',
        userEmail = (doc.data() as Map<String, dynamic>)['userEmail'] ?? '',
        originalUserId =
            (doc.data() as Map<String, dynamic>)['originalUserId'] ?? '',
        isRepost = true,
        createdAt =
            ((doc.data() as Map<String, dynamic>)['createdAt'] as Timestamp?)
                    ?.toDate() ??
                DateTime.now(),
        ownIndex = -1,
        note = (doc.data() as Map<String, dynamic>)['note'] as String?,
        sharedByName =
            (doc.data() as Map<String, dynamic>)['sharedByName'] as String?,
        sharedByUserId =
            (doc.data() as Map<String, dynamic>)['sharedBy'] as String?,
        sharedByPhoto =
            (doc.data() as Map<String, dynamic>)['sharedByPhoto'] as String?;
}

// "Fly Memories" card - Facebook's "On This Day" idea, Fly's own version.
// Shows once per profile visit; dismissing just hides it for this viewing,
// it'll show again the next time the profile is opened.
class _MemoryBanner extends StatefulWidget {
  final String videoUrl;
  final int yearsAgo;
  final VoidCallback onTap;

  const _MemoryBanner({
    required this.videoUrl,
    required this.yearsAgo,
    required this.onTap,
  });

  @override
  State<_MemoryBanner> createState() => _MemoryBannerState();
}

class _MemoryBannerState extends State<_MemoryBanner> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();

    final String label = widget.yearsAgo == 1
        ? '1 year ago today'
        : '${widget.yearsAgo} years ago today';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              colors: [Color(0xFF2E6BFF), Color(0xFF35E1F2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(2),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF161A1E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.horizontal(left: Radius.circular(12)),
                  child: CachedNetworkImage(
                    imageUrl: cloudinaryThumbUrl(widget.videoUrl),
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    placeholder: (_, __) =>
                        Container(color: Colors.grey.shade900),
                    errorWidget: (_, __, ___) =>
                        Container(color: Colors.grey.shade900),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fly Memories',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon:
                      const Icon(Icons.close, color: Colors.white54, size: 18),
                  onPressed: () => setState(() => _dismissed = true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Screen for editing the profile name and photo
class EditProfileScreen extends StatefulWidget {
  final String currentName;
  final String? currentPhotoUrl;

  const EditProfileScreen({
    super.key,
    required this.currentName,
    required this.currentPhotoUrl,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Bunny Storage CDN hostname (not secret - just an address). The
  // storage zone name and its password are Cloudflare Worker secrets -
  // see the Worker's /upload-image handler in livekit_token_worker.js.
  static const String _bunnyImagesCdnHostname =
      'fly-images-aungdev756617.b-cdn.net';

  late final TextEditingController _nameController;
  Uint8List? _pickedImageBytes;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Shows a bottom sheet so the user can choose Camera or Gallery
  Future<void> _showImageSourceSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[700],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.white),
                title: const Text('Take Photo',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title: const Text('Choose from Gallery',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? picked = await picker.pickImage(
        source: source,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.front,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _pickedImageBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not get photo: $e')),
        );
      }
    }
  }

  // Uploads the picked image to Bunny Storage (via the Worker's
  // /upload-image pass-through - see livekit_token_worker.js) and returns
  // its public URL.
  Future<String?> _uploadImage(Uint8List bytes) async {
    // A short, ASCII-only, already-unique file name - the Worker rejects
    // anything else, since an HTTP header value can't safely carry
    // arbitrary Unicode (this bit Fly's video-title header before - see
    // upload_screen.dart). Keyed by uid + timestamp so re-uploading a new
    // profile photo never collides with (or overwrites) an old one.
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? 'anon';
    final String fileName =
        '${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final Map<String, String> authHeaders = await workerAuthHeaders();
    final http.Response response = await http
        .post(
          Uri.parse('$kTokenServerUrl/upload-image'),
          headers: {
            ...authHeaders,
            'X-File-Name': fileName,
            'Content-Type': 'image/jpeg',
          },
          body: bytes,
        )
        .timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      throw Exception('Image upload failed: ${response.body}');
    }

    return 'https://$_bunnyImagesCdnHostname/$fileName';
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      // The name is shown everywhere (feed, comments, search) - check it
      // first (21 Oct 2026, ModerationService).
      final ModerationResult nameCheck = await ModerationService.checkText(
          _nameController.text, ModerationKind.name);
      if (!mounted) return;
      if (!nameCheck.ok) {
        setState(() {
          _isSaving = false;
          _errorMessage = nameCheck.message;
        });
        return;
      }

      String? photoUrl = widget.currentPhotoUrl;

      // Upload a new photo only if the user picked one - checked first
      // (21 Oct 2026: nudity / graphic violence / self-harm, see
      // moderation_service.dart).
      if (_pickedImageBytes != null) {
        final ModerationResult photoCheck =
            await ModerationService.checkImage(_pickedImageBytes!);
        if (!mounted) return;
        if (!photoCheck.ok) {
          setState(() {
            _isSaving = false;
            _errorMessage = photoCheck.message;
          });
          return;
        }
        photoUrl = await _uploadImage(_pickedImageBytes!);
      }

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'displayName': _nameController.text.trim(),
        'photoUrl': photoUrl ?? '',
        // 2 Dec 2026 (B1): no 'email' on users/{uid} - every signed-in
        // user can read that doc.
      }, SetOptions(merge: true));

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
        _errorMessage = 'Save failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasNewImage = _pickedImageBytes != null;
    final bool hasExistingImage =
        widget.currentPhotoUrl != null && widget.currentPhotoUrl!.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title:
            const Text('Edit Profile', style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: Text(
              _isSaving ? 'Saving...' : 'Save',
              style: const TextStyle(
                  color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Tappable avatar to pick a new photo (opens Camera / Gallery sheet)
            GestureDetector(
              onTap: _isSaving ? null : _showImageSourceSheet,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFFFF4B6E), Color(0xFF9C4DFF)],
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey[850],
                      backgroundImage: hasNewImage
                          ? MemoryImage(_pickedImageBytes!)
                          : (hasExistingImage
                              ? NetworkImage(widget.currentPhotoUrl!)
                              : null) as ImageProvider?,
                      child: (!hasNewImage && !hasExistingImage)
                          ? const Icon(Icons.person,
                              color: Colors.white, size: 50)
                          : null,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.redAccent,
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap photo to change',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            const SizedBox(height: 28),
            // Name field
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Display Name',
                style: TextStyle(color: Colors.grey[400], fontSize: 13),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Enter your name',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// A single video thumbnail tile that shows the first frame of the video
// 20 Nov 2026: drawn as an airplane window ("Window seats",
// window_tile.dart) instead of a TikTok-style square tile.
class _VideoThumbnail extends StatelessWidget {
  final String videoUrl;
  final String caption;
  final String postId;
  final bool isRepost;

  const _VideoThumbnail({
    required this.videoUrl,
    required this.caption,
    required this.postId,
    this.isRepost = false,
  });

  @override
  Widget build(BuildContext context) {
    return FlyWindowTile(
      videoUrl: videoUrl,
      postId: postId,
      isRepost: isRepost,
    );
  }
}

// Account deletion, part 2 (4 Oct 2026): removes what the Firestore rules
// let me remove about myself, each step best-effort so one failure never
// blocks deleting the account:
//   - friends, BOTH sides (users/{me}/friends/x and users/x/friends/{me});
//   - friend requests sent TO me (requests I sent clean themselves up:
//     the other person's Friend Requests screen drops ones whose sender
//     no longer exists - friend_requests_screen.dart);
//   - private/searchHistory, saved/, notifications/;
//   - my blocks + their blockedBy mirrors.
// (Deleting users/{me} itself does NOT delete its subcollections - that's
// why each one is cleared here.)
Future<void> _deleteSocialData(FirebaseFirestore firestore, String uid) async {
  final me = firestore.collection('users').doc(uid);

  Future<void> each(
    String sub,
    Future<void> Function(QueryDocumentSnapshot<Map<String, dynamic>> d) fn,
  ) async {
    try {
      final snap = await me.collection(sub).get();
      for (final d in snap.docs) {
        try {
          await fn(d);
        } catch (_) {}
      }
    } catch (_) {}
  }

  await each('friends', (d) async {
    await firestore
        .collection('users')
        .doc(d.id)
        .collection('friends')
        .doc(uid)
        .delete();
    await d.reference.delete();
  });
  await each('friendRequests', (d) => d.reference.delete());
  await each('blocked', (d) async {
    await firestore
        .collection('users')
        .doc(d.id)
        .collection('blockedBy')
        .doc(uid)
        .delete();
    await d.reference.delete();
  });
  await each('saved', (d) => d.reference.delete());
  await each('notifications', (d) => d.reference.delete());
  try {
    await me.collection('private').doc('searchHistory').delete();
  } catch (_) {}
}
