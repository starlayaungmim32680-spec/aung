// 20 Nov 2026 - "Window seats": profile / public profile / search video
// tiles drawn as airplane windows (Ko picked design A on the canvas "Fly
// profile video grid - ideas") instead of TikTok's square grid.
//
//   - a rounded "window" frame (navy) around the thumbnail, a soft glare
//     at the top of the glass, the view count in a pill at the BOTTOM
//     CENTRE (TikTok puts it bottom-left);
//   - "Passport stamp" (Fly's own idea): on someone else's profile and in
//     search, a video I have already watched gets a GOLD frame and a
//     round stamp with a plane, tilted like a real passport stamp - "I
//     have been here". (Other apps use a thin progress line.)
//
// Watched = my posts/{postId}/views/{me} doc exists (written by the feed
// when I first watch a video). [WatchedVideos] keeps the answers for the
// app run, and the feed marks a video the moment it is watched, so going
// back to a profile shows the stamp at once.

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'media_utils.dart';
import 'video_call_screen.dart' show kTokenServerUrl;
import 'worker_auth.dart';

class WatchedVideos {
  WatchedVideos._();

  /// Post ids I have watched (known so far this app run).
  static final ValueNotifier<Set<String>> watched =
      ValueNotifier<Set<String>>(<String>{});
  static final Set<String> _checked = <String>{};
  static String? _uid;

  // 21 Nov 2026 (Fly Mix): the watched ids are also kept ON THE PHONE
  // (SharedPreferences, per account), so after a restart the Home feed
  // already knows what I have seen - no reads needed.
  // 28 Nov 2026 (W1): newest 5,000 (was 800) - For You now leaves watched
  // videos out completely, so the list must be long (~100 KB).
  static const int _keep = 5000;
  static Timer? _saveTimer;

  // 28 Nov 2026 (W3): the ids also go to the Worker (D1 table `seen`,
  // POST /seen-add) in small batches, and a phone with an empty or old
  // list fetches them back (POST /seen-list, at most once a day) - so a
  // reinstall or another phone does not show watched videos again.
  static final List<String> _pending = <String>[];
  static Timer? _pushTimer;
  static bool _pushing = false;
  static const int _pushBatch = 20;

  // 2 Dec 2026 (bug B3): _pending is also kept ON THE PHONE
  // (SharedPreferences 'seen_pending_<uid>'). Before it lived only in
  // memory: closing the app within the 20 s wait lost those ids for good
  // (the video was already in the saved watched list, so mark() never
  // sent it again) - since S3 (1 Dec) that also lost the VIEW. Now the
  // ids are saved at once, sent when the app goes to the background
  // (_SeenFlushOnPause), and re-sent at the next start if still unsent.
  static String _pendingKey(String uid) => 'seen_pending_$uid';
  static void _savePending() {
    final String? uid = _uid;
    if (uid == null) return;
    final List<String> copy = List<String>.of(_pending);
    SharedPreferences.getInstance()
        .then((p) => copy.isEmpty
            ? p.remove(_pendingKey(uid))
            : p.setStringList(_pendingKey(uid), copy))
        .catchError((Object _) => false);
  }

  /// Sends what is waiting right now (app going to the background).
  static void flushNow() {
    if (_pending.isEmpty) return;
    _pushTimer?.cancel();
    _push();
  }

  static String? _me() {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != _uid) {
      // Another account signed in - forget the old one's answers.
      _uid = uid;
      _checked.clear();
      _pending.clear();
      _pushTimer?.cancel();
      watched.value = <String>{};
      _load(uid);
    }
    return uid;
  }

  /// Called once at app start (main), never waits for anything.
  // 1 Dec 2026: also follows sign-in changes. Before, the list switched
  // only when a video was marked, so after signing out and into another
  // (or a brand-new) account Home still hid the OLD account's watched
  // videos - a new account saw "You're all caught up" at once. This
  // listener is added before runApp, so it runs before Home is rebuilt
  // for the new account.
  static StreamSubscription<User?>? _authSub;
  static _SeenFlushOnPause? _lifecycle;
  static void warmUp() {
    _me();
    _authSub ??= FirebaseAuth.instance.authStateChanges().listen((_) => _me());
    if (_lifecycle == null) {
      _lifecycle = _SeenFlushOnPause();
      WidgetsBinding.instance.addObserver(_lifecycle!);
    }
  }

  static void _load(String? uid) {
    if (uid == null) return;
    SharedPreferences.getInstance().then((p) {
      if (_uid != uid) return; // account changed meanwhile
      final List<String> ids = p.getStringList('watched_$uid') ?? const [];
      if (ids.isNotEmpty) {
        watched.value = <String>{...ids, ...watched.value};
        _checked.addAll(ids);
      }
      // B3: ids watched last time but never sent (app closed too soon).
      final List<String> unsent =
          p.getStringList(_pendingKey(uid)) ?? const <String>[];
      if (unsent.isNotEmpty) {
        for (final String id in unsent) {
          if (!_pending.contains(id)) _pending.add(id);
        }
        _pushTimer?.cancel();
        _pushTimer = Timer(const Duration(seconds: 3), _push);
      }
      _pullOncePerDay(uid, p);
    }).catchError((Object _) {});
  }

  /// Delete account (1 Dec 2026): stop sending watched ids, then delete
  /// all of mine on the Worker (POST /seen-clear) and on this phone. Must
  /// run BEFORE user.delete() - it needs my sign-in token. Before, ids
  /// still waiting for the 20 s timer were sent AFTER the server had
  /// cleaned up, so a deleted account's rows stayed in D1. Best-effort.
  static Future<void> forgetForDeletedAccount() async {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    _pushTimer?.cancel();
    _pending.clear();
    _saveTimer?.cancel();
    watched.value = <String>{};
    _checked.clear();
    // Wait for a send that is already on its way, so it can't land after
    // the clean-up below.
    for (int i = 0; i < 30 && _pushing; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    try {
      await http
          .post(
            Uri.parse('$kTokenServerUrl/seen-clear'),
            headers: {
              ...await workerAuthHeaders(),
              'Content-Type': 'application/json',
            },
            body: '{}',
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('WatchedVideos: seen-clear failed ($e)');
    }
    if (uid != null) {
      try {
        final SharedPreferences p = await SharedPreferences.getInstance();
        await p.remove('watched_$uid');
        await p.remove('watched_pull_$uid');
        await p.remove(_pendingKey(uid));
      } catch (_) {}
    }
  }

  // W3: fetch my watched ids from the Worker (other phone / reinstall).
  static Future<void> _pullOncePerDay(String uid, SharedPreferences p) async {
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    if (p.getString('watched_pull_$uid') == today) return;
    try {
      final http.Response res = await http
          .post(
            Uri.parse('$kTokenServerUrl/seen-list'),
            headers: {
              ...await workerAuthHeaders(),
              'Content-Type': 'application/json',
            },
            body: '{}',
          )
          .timeout(const Duration(seconds: 15));
      if (_uid != uid || res.statusCode != 200) return;
      final Object? decoded = jsonDecode(res.body);
      final Object? raw = decoded is Map ? decoded['ids'] : null;
      if (raw is! List) return;
      final List<String> ids = raw.whereType<String>().toList();
      await p.setString('watched_pull_$uid', today);
      if (ids.isEmpty) return;
      // Newest first from the server -> oldest first here.
      watched.value = <String>{...ids.reversed, ...watched.value};
      _checked.addAll(ids);
      _save();
    } catch (e) {
      debugPrint('WatchedVideos: seen-list failed ($e)');
    }
  }

  // W3: send newly watched ids to the Worker, a few at a time.
  static void _queuePush(String postId) {
    _pending.add(postId);
    _savePending();
    _pushTimer?.cancel();
    _pushTimer = Timer(
      Duration(seconds: _pending.length >= _pushBatch ? 0 : 20),
      _push,
    );
  }

  static Future<void> _push() async {
    if (_pushing || _pending.isEmpty || _uid == null) return;
    _pushing = true;
    final String uid = _uid!;
    final List<String> batch = _pending.take(100).toList();
    bool sent = false;
    try {
      final http.Response res = await http
          .post(
            Uri.parse('$kTokenServerUrl/seen-add'),
            headers: {
              ...await workerAuthHeaders(),
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'ids': batch}),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      sent = true;
      if (_uid == uid) {
        _pending.removeWhere(batch.contains);
        _savePending();
      }
    } catch (e) {
      // Kept in _pending - sent with the next one I watch.
      if (_pending.length > 500) {
        _pending.removeRange(0, _pending.length - 500);
        if (_uid == uid) _savePending();
      }
      debugPrint('WatchedVideos: seen-add failed ($e)');
    } finally {
      _pushing = false;
    }
    // More piled up while sending -> send those too.
    if (sent && _pending.length >= _pushBatch && _uid == uid) {
      _pushTimer?.cancel();
      _pushTimer = Timer(const Duration(seconds: 1), _push);
    }
  }

  static void _save() {
    final String? uid = _uid;
    if (uid == null) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), () {
      final List<String> all = watched.value.toList();
      final List<String> keep =
          all.length > _keep ? all.sublist(all.length - _keep) : all;
      SharedPreferences.getInstance()
          .then((p) => p.setStringList('watched_$uid', keep))
          .catchError((Object _) => false);
    });
  }

  /// The feed calls this when I watch a video.
  static void mark(String postId) {
    if (postId.isEmpty || _me() == null) return;
    _checked.add(postId);
    if (watched.value.contains(postId)) return;
    watched.value = <String>{...watched.value, postId};
    _save();
    _queuePush(postId);
  }

  /// Looks it up once per app run (one small read: my own view doc).
  static void check(String postId) {
    final String? me = _me();
    if (postId.isEmpty || me == null || _checked.contains(postId)) return;
    _checked.add(postId);
    FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .collection('views')
        .doc(me)
        .get()
        .then((d) {
      if (d.exists) mark(postId);
    }).catchError((Object _) {
      _checked.remove(postId); // try again next time
    });
  }
}

// 2 Dec 2026 (bug B3): sends the waiting watched ids as soon as the app
// goes to the background (the 20 s timer may never fire after that).
class _SeenFlushOnPause with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      WatchedVideos.flushNow();
    }
  }
}

class FlyWindowTile extends StatefulWidget {
  final String videoUrl;
  final String postId;
  final bool isRepost;

  /// Show the gold frame + passport stamp when I watched it (other
  /// people's videos only).
  final bool showWatched;

  const FlyWindowTile({
    super.key,
    required this.videoUrl,
    required this.postId,
    this.isRepost = false,
    this.showWatched = false,
  });

  @override
  State<FlyWindowTile> createState() => _FlyWindowTileState();
}

class _FlyWindowTileState extends State<FlyWindowTile> {
  late Stream<DocumentSnapshot<Map<String, dynamic>>> _post;

  static const List<Color> _navy = [Color(0xFF33406A), Color(0xFF1B2340)];
  static const List<Color> _gold = [Color(0xFFF2C46D), Color(0xFFA87E33)];
  static const Color _goldInk = Color(0xFFF2C46D);

  @override
  void initState() {
    super.initState();
    _post = _postStream();
    if (widget.showWatched) WatchedVideos.check(widget.postId);
  }

  @override
  void didUpdateWidget(covariant FlyWindowTile old) {
    super.didUpdateWidget(old);
    if (old.postId != widget.postId) {
      _post = _postStream();
      if (widget.showWatched) WatchedVideos.check(widget.postId);
    }
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> _postStream() =>
      FirebaseFirestore.instance
          .collection('posts')
          .doc(widget.postId)
          .snapshots();

  static String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  Widget _thumb() {
    final String thumbUrl = cloudinaryThumbUrl(widget.videoUrl);
    const Widget fallback = Center(
      child: Icon(Icons.play_circle_outline, color: Colors.white30, size: 30),
    );
    if (thumbUrl.isEmpty) return fallback;
    return CachedNetworkImage(
      imageUrl: thumbUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => const Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child:
              CircularProgressIndicator(strokeWidth: 2, color: Colors.white24),
        ),
      ),
      errorWidget: (context, url, error) => fallback,
    );
  }

  Widget _viewsPill() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _post,
      builder: (context, snap) {
        final int views =
            (snap.data?.data()?['viewCount'] as num?)?.toInt() ?? 0;
        return Container(
          padding: const EdgeInsets.fromLTRB(5, 2, 8, 2),
          decoration: BoxDecoration(
            color: const Color(0xA0080C1E),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 14),
              const SizedBox(width: 1),
              Text(
                _fmt(views),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stamp() {
    return Transform.rotate(
      angle: -14 * math.pi / 180,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xEB17203F),
          border: Border.all(color: _goldInk, width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x40F2C46D), spreadRadius: 2),
          ],
        ),
        child: Transform.rotate(
          angle: math.pi / 4,
          child: const Icon(Icons.flight_rounded, color: _goldInk, size: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: WatchedVideos.watched,
      builder: (context, watched, _) {
        final bool seen = widget.showWatched && watched.contains(widget.postId);
        return LayoutBuilder(builder: (context, box) {
          // An oval-ish window: corners about a third of the width.
          final double r = box.maxWidth * 0.34;
          return Semantics(
            label: seen ? 'Video, watched' : 'Video',
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(r),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: seen ? _gold : _navy,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x59000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(r - 4),
                      child: ColoredBox(
                        color: const Color(0xFF151B33),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _thumb(),
                            // Glare on the top of the glass.
                            const Align(
                              alignment: Alignment.topCenter,
                              child: SizedBox(
                                height: 18,
                                width: double.infinity,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0x38FFFFFF),
                                        Color(0x00FFFFFF),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (widget.isRepost)
                              Positioned(
                                top: 10,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Color(0x8C000000),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.repeat_rounded,
                                        color: Colors.white, size: 13),
                                  ),
                                ),
                              ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 8,
                              child: Center(child: _viewsPill()),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (seen) Positioned(right: -4, top: -4, child: _stamp()),
              ],
            ),
          );
        });
      },
    );
  }
}
