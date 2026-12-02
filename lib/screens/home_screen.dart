import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import '../video_disk_cache.dart';
import 'notifications_screen.dart';
import 'public_profile_screen.dart';
import 'story_screen.dart';
import 'search_screen.dart';
import 'upload_screen.dart';
import 'live_screen.dart';
import 'sound_screen.dart';
import 'video_effects_screen.dart';
import 'video_filters.dart';
import 'translation_service.dart';
import 'text_overlay_style.dart';
import 'gifting.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'media_utils.dart';
import 'data_saver_hls.dart';
import 'moderation_service.dart';
import 'video_preload_cache.dart';
import 'video_upload_service.dart' show isDeadVideoUrl, isVideoVisibleTo;
import 'post_audience.dart';
import 'report_sheet.dart';
import 'report_review.dart';
import 'circle_posts.dart';
import 'local_video_cache.dart';
import 'view_history.dart' show showPostViewersSheet;
import 'window_tile.dart' show WatchedVideos;
import 'feed_mix.dart';
import 'feed_pager.dart';
import 'server_feed.dart';
import 'live_sky.dart';
import 'call_push_service.dart' show sendActivityPush;
import '../block_service.dart';
import '../search_service.dart' show SearchService;

// Pieces of this screen that live in their own files (same library).
part 'home/home_fx_widgets.dart';
part 'home/home_comments.dart';
part 'home/home_post_info.dart';
part 'home/home_notification_post.dart';
part 'home/home_feeds.dart';
part 'home/home_video_post.dart';

// Watches full-screen route pushes so a playing video can pause itself
// when the user navigates somewhere else. Registered in main.dart.
// Typed to PageRoute (not ModalRoute) so bottom sheets like the comments
// sheet don't pause playback - only real screen changes do.
final RouteObserver<PageRoute<dynamic>> flyRouteObserver =
    RouteObserver<PageRoute<dynamic>>();

// Available reaction types and their emojis
const Map<String, String> kReactions = {
  'like': '👍',
  'love': '❤️',
  'haha': '😂',
  'wow': '😮',
  'sad': '😢',
  'angry': '😡',
};

// Two small cross-screen signals that let MainNavigationScreen's back-button
// handling talk to whichever HomeScreen is currently mounted, without
// needing a GlobalKey into its private State:
//   - homeFeedAtTop tracks whether the video feed is currently scrolled to
//     its very first video.
//   - homeFeedScrollToTopSignal is "pinged" (value incremented) to make the
//     feed animate back to the first video.
final ValueNotifier<bool> homeFeedAtTop = ValueNotifier<bool>(true);
final ValueNotifier<int> homeFeedScrollToTopSignal = ValueNotifier<int>(0);
// True while browsing the Home video feed should hide MainNavigationScreen's
// bottom bar - set to false while actively swiping down to later videos,
// back to true when swiping back up towards earlier ones. Facebook-style:
// the bar tucks away for an immersive view, then comes back the moment you
// scroll the other way.
final ValueNotifier<bool> homeFeedScrollingDown = ValueNotifier<bool>(false);
// Pinged by UploadScreen right after a post finishes uploading, so
// MainNavigationScreen can jump the person straight from Upload to the
// Home tab, at the newest video, instead of leaving them on the Upload
// screen to find it themselves.
final ValueNotifier<int> navigateToHomeSignal = ValueNotifier<int>(0);

// How many Everyone posts / reposts a LIVE list may hold (25 Oct 2026,
// "Who can watch" step B2). Still used by the screens that listen live
// (Shorts, comments' "more videos"). Home and SingleVideoScreen load in
// pages instead (21 Nov 2026, S1, feed_pager.dart).
const int kHomeFeedLimit = 100;

// 21 Nov 2026 (S1): page sizes (30 so Fly Mix still has enough to mix) -
// one .get() each, the next page when the
// person is [kFeedLoadMoreAhead] videos from the end.
const int kFeedPostsPage = 30;
const int kFeedRepostsPage = 10;
const int kFeedLoadMoreAhead = 5;

// 21 Nov 2026 (S1): posts I deleted in this run. The paged lists are not
// live any more, so a deleted post would stay in them until a refresh -
// feeds leave these out at once (_VideoPostItem adds the id).
final ValueNotifier<Set<String>> homeDeletedPosts =
    ValueNotifier<Set<String>>(<String>{});

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  // Last page index seen in the feed's onPageChanged, so it can tell
  // whether a swipe went forward (later videos) or backward (earlier
  // ones) - drives the bottom bar's hide-on-scroll-down behavior in
  // MainNavigationScreen (homeFeedScrollingDown).
  int _lastPageIndex = 0;

  // 21 Nov 2026 (S1, feed_pager.dart): Everyone posts and reposts load
  // in pages with one .get() each - no live listening to the whole list
  // (that cost one read on every open phone for every like / view).
  // Created ONCE here, not inside build().
  late final FeedPager _posts;
  late final FeedPager _reposts;
  // 25 Nov 2026 (S2, server_feed.dart): For You comes from the Worker's
  // ready-made list (0 Firestore reads). The pages above load only when
  // they are needed: the Following tab, or the server list failed.
  final ServerFeed _server = ServerFeed();
  bool _pagersStarted = false;
  void _startPagers() {
    if (_pagersStarted) return;
    _pagersStarted = true;
    _posts.refresh();
    _reposts.refresh();
  }

  // For You from the server list (until it fails); Following always from
  // the Firestore pages.
  bool get _fromServer => !_followingOnly && !_server.failed;
  // Pages loaded on their own because too few videos were left to show
  // (Following tab, many blocked) - capped so it never walks the whole
  // database. Reset on refresh / tab change.
  int _autoPages = 0;
  static const int _maxAutoPages = 4;
  // Posts only my circle may see (my own + friends' / followed accounts'
  // non-public ones) - see circle_posts.dart (25 Oct 2026, step B2).
  final CirclePostsFeed _circle = CirclePostsFeed();

  // "For You" (everything) vs "Following" (only people you follow)
  bool _followingOnly = false;

  // 21 Nov 2026 - "Fly Mix" (feed_mix.dart): the For You order, decided
  // ONCE per app run (feed keys), so the list never jumps around while
  // watching (likes / views changing re-run build()). New videos from
  // others go to the end; my own fresh upload goes first.
  final List<String> _mixOrder = [];
  // The Instant Start video is pinned first only on the very first mix of
  // this run - a pull-to-refresh should start with a different one.
  bool _firstMix = true;

  List<_FeedItem> _mixed(List<_FeedItem> items) {
    final String? me = FirebaseAuth.instance.currentUser?.uid;
    final Set<String> watched = WatchedVideos.watched.value;
    final String? launchUrl = LaunchVideo.warmedUrl;
    final DateTime now = DateTime.now();
    final Map<String, _FeedItem> byKey = {
      for (final _FeedItem i in items) i.feedKey: i,
    };
    bool ownFresh(_FeedItem i) =>
        !i.isRepost &&
        i.originalUserId == me &&
        now.difference(i.createdAt).inMinutes < 15;
    double score(_FeedItem i) => FeedMix.score(
          key: i.feedKey,
          ageHours: now.difference(i.createdAt).inMinutes / 60,
          reactions: i.reactionCount,
          views: i.viewCount,
          watched: watched.contains(i.postId),
          pinned: ownFresh(i) ||
              (_firstMix &&
                  _mixOrder.isEmpty &&
                  launchUrl != null &&
                  i.videoUrl == launchUrl),
        );
    List<_FeedItem> ranked(Iterable<_FeedItem> list) {
      final List<_FeedItem> l = list.toList();
      final Map<String, double> s = {for (final i in l) i.feedKey: score(i)};
      l.sort((a, b) => s[b.feedKey]!.compareTo(s[a.feedKey]!));
      return FeedMix.spreadCreators<_FeedItem>(
          l, (i) => (i.isRepost ? i.sharedByUserId : i.originalUserId) ?? '');
    }

    // 28 Nov 2026 (W1, Ko: "never show a video I already watched" -
    // option (b): never again, not even after everything is watched):
    // For You = only videos I have NOT watched (3 s or more, see
    // WatchedVideos); after the last one comes the "You're all caught
    // up" page (_CaughtUpEnd). My own videos are left out too (only my
    // fresh upload is shown, first). Decided when the mix is made / a
    // video arrives, so a video I am watching never disappears under my
    // finger.
    bool hidden(_FeedItem i) =>
        !ownFresh(i) &&
        (watched.contains(i.postId) ||
            (i.isRepost ? i.sharedByUserId == me : i.originalUserId == me));

    if (_mixOrder.isEmpty) {
      _mixOrder
          .addAll(ranked(items.where((i) => !hidden(i))).map((i) => i.feedKey));
      if (_mixOrder.isNotEmpty) _firstMix = false;
    } else {
      _mixOrder.removeWhere((k) => !byKey.containsKey(k));
      final Set<String> known = _mixOrder.toSet();
      for (final _FeedItem i in ranked(
          items.where((i) => !known.contains(i.feedKey) && !hidden(i)))) {
        if (ownFresh(i)) {
          _mixOrder.insert(0, i.feedKey);
        } else {
          _mixOrder.add(i.feedKey);
        }
      }
    }
    _postIdOfKey
      ..clear()
      ..addAll({for (final String k in _mixOrder) k: byKey[k]!.postId});
    return [for (final String k in _mixOrder) byKey[k]!];
  }

  // Feed key -> post id of what is in the order (filled by _mixed).
  final Map<String, String> _postIdOfKey = {};

  /// How many videos I have NOT watched yet are left in the For You order
  /// - goes down as I watch.
  int get _unwatchedLeft {
    final Set<String> w = WatchedVideos.watched.value;
    int n = 0;
    for (final String k in _mixOrder) {
      if (!w.contains(_postIdOfKey[k])) n++;
    }
    return n;
  }

  // 28 Nov 2026 (W2): fewer than this many unwatched videos left -> ask
  // the Worker for its next page of 200.
  static const int _serverMoreBelow = 15;
  void _maybeLoadMoreServer() {
    if (!_fromServer || !_server.hasMore || _server.isLoadingMore) return;
    if (_unwatchedLeft >= _serverMoreBelow) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _server.loadMore();
    });
  }

  Set<String> _followingIds = {};
  StreamSubscription<QuerySnapshot>? _followingSub;

  // Accounts to hide - people I blocked AND people who blocked me (see
  // block_service.dart). Their posts/reposts never show, on either tab.
  Set<String> _blockedIds = BlockService.instance.hidden.value;
  void _onBlockedChanged() {
    if (mounted) {
      setState(() => _blockedIds = BlockService.instance.hidden.value);
    }
  }

  // Videos I reported (30 Oct 2026). A copy of ReportedPosts.ids, taken
  // only when the feed starts over (app start / sign-in, For You <->
  // Following, Back to the top) - never at the moment I report, so the
  // feed doesn't jump; until then the "Thanks for reporting" cover shows.
  Set<String> _hiddenReported = Set.of(ReportedPosts.instance.ids.value);
  void _refreshHiddenReported() {
    if (mounted) {
      setState(
          () => _hiddenReported = Set.of(ReportedPosts.instance.ids.value));
    }
  }

  @override
  void initState() {
    super.initState();
    // Stop the phone from dimming/locking while videos are playing.
    WakelockPlus.enable();
    homeFeedScrollToTopSignal.addListener(_onScrollToTopSignal);
    BlockService.instance.hidden.addListener(_onBlockedChanged);
    ReportedPosts.instance.loaded.addListener(_refreshHiddenReported);
    // 25 Oct 2026 ("Who can watch" step B2): only Everyone posts, newest
    // kHomeFeedLimit - before, every post in the database was downloaded
    // on every phone. Needs the composite index posts: audience Asc +
    // createdAt Desc (AI_CONTEXT). Private posts of my circle come from
    // _circle instead.
    // 21 Nov 2026 (S1): same queries, now in pages (feed_pager.dart).
    // 25 Nov 2026 (S2): not loaded here any more - see _startPagers.
    _posts = FeedPager(
      FirebaseFirestore.instance
          .collection('posts')
          .where('audience', isEqualTo: 'everyone')
          .orderBy('createdAt', descending: true),
      pageSize: kFeedPostsPage,
    );
    _reposts = FeedPager(
      FirebaseFirestore.instance
          .collection('reposts')
          .orderBy('createdAt', descending: true),
      pageSize: kFeedRepostsPage,
    );
    // S2: For You = the server list; only if that fails, the pages.
    _server.refresh().then((_) {
      if (mounted && _server.failed) _startPagers();
    });
    _circle.start();

    // Keep the set of followed accounts up to date so the Following
    // tab reacts immediately when you follow or unfollow someone.
    final String? myId = FirebaseAuth.instance.currentUser?.uid;
    if (myId != null) {
      _followingSub = FirebaseFirestore.instance
          .collection('users')
          .doc(myId)
          .collection('following')
          .snapshots()
          .listen((snap) {
        if (mounted) {
          setState(() {
            _followingIds = snap.docs.map((d) => d.id).toSet();
          });
        }
      });
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    homeFeedScrollToTopSignal.removeListener(_onScrollToTopSignal);
    _followingSub?.cancel();
    BlockService.instance.hidden.removeListener(_onBlockedChanged);
    ReportedPosts.instance.loaded.removeListener(_refreshHiddenReported);
    _circle.dispose();
    _server.dispose();
    _posts.dispose();
    _reposts.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // Called when MainNavigationScreen pings homeFeedScrollToTopSignal (the
  // phone's Back button while the feed is scrolled down) - animates back
  // to the very first video, Facebook-style.
  void _onScrollToTopSignal() {
    if (!mounted || !_pageController.hasClients) return;
    _pageController
        .animateToPage(
          0,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
        )
        // Back at the top = the feed starts over: leave out what I
        // reported since (30 Oct 2026).
        .then((_) => _refreshHiddenReported());
  }

  // Next page of both lists (S1) - called near the end of the feed.
  // S2: the server list comes whole (~200 videos), no pages.
  void _loadMore() {
    if (_fromServer) {
      // 28 Nov 2026 (W2): the next server page, if there is one.
      _server.loadMore();
      return;
    }
    _posts.loadMore();
    _reposts.loadMore();
  }

  // Pull-to-refresh at the first video (S1): newest posts again and a NEW
  // Fly Mix order; what I reported since is left out.
  // S2: For You asks the Worker again (the pages only if already in use).
  Future<void> _refresh() async {
    await Future.wait([
      // 26 Nov 2026: fresh - the Worker rebuilds first if needed, so a
      // video someone just posted is in the new list.
      if (!_followingOnly) _server.refresh(fresh: true),
      if (_pagersStarted) ...[_posts.refresh(), _reposts.refresh()],
    ]);
    if (!mounted) return;
    if (_server.failed) _startPagers();
    setState(() {
      _mixOrder.clear();
      _autoPages = 0;
      _hiddenReported = Set.of(ReportedPosts.instance.ids.value);
    });
    if (_pageController.hasClients) _pageController.jumpToPage(0);
  }

  // Too few videos to swipe through (Following tab, blocked accounts):
  // fetch another page on our own, at most [_maxAutoPages] times.
  void _maybeAutoLoad(int visibleCount) {
    if (_fromServer || !_pagersStarted) return;
    if (visibleCount >= 2 * kFeedLoadMoreAhead) return;
    if (_autoPages >= _maxAutoPages) return;
    if (_posts.isLoading || _reposts.isLoading) return;
    if (!_posts.hasMore && !_reposts.hasMore) return;
    if (!_posts.loaded.value || !_reposts.loaded.value) return;
    _autoPages++;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadMore();
    });
  }

  void _goToNextVideo(int totalCount) {
    final int? currentPage = _pageController.page?.round();
    if (currentPage != null && currentPage < totalCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // One of the two feed tabs at the top of the home screen
  Widget _feedTab(String label, bool followingTab) {
    final bool isActive = _followingOnly == followingTab;
    return GestureDetector(
      onTap: () {
        if (_followingOnly == followingTab) return;
        // S2: the Following tab is filtered from the Firestore pages.
        if (followingTab) _startPagers();
        setState(() {
          _followingOnly = followingTab;
          _autoPages = 0;
          // The other tab starts from the top - leave out what I reported.
          _hiddenReported = Set.of(ReportedPosts.instance.ids.value);
        });
        // Start the newly selected feed from the top.
        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.white54,
              fontSize: 17,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              shadows: const [Shadow(color: Colors.black, blurRadius: 6)],
            ),
          ),
          const SizedBox(height: 3),
          Container(
            height: 2,
            width: isActive ? 22 : 0,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // 21 Nov 2026 (S1): rebuilt when a page arrives, my circle changes
      // or I delete a post - not on every like / view somewhere.
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _circle.docs,
          _posts.docs,
          _reposts.docs,
          _posts.loaded,
          _reposts.loaded,
          _server.items,
          _server.loaded,
          homeDeletedPosts,
        ]),
        builder: (context, _) {
          final List<QueryDocumentSnapshot> circleDocs = _circle.docs.value;
          final bool fromServer = _fromServer;
          if (fromServer) {
            // S2: wait for the server list (a failure counts as loaded
            // and switches to the pages).
            if (!_server.loaded.value) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.redAccent),
              );
            }
          } else {
            if (!_pagersStarted) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _startPagers();
              });
            }
            // Wait for BOTH first pages (S1), so the first Fly Mix ranks
            // posts and reposts together. A failed page counts as loaded.
            if (!_posts.loaded.value || !_reposts.loaded.value) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.redAccent),
              );
            }
          }
          final Set<String> deleted = homeDeletedPosts.value;

          // My circle's posts (live) + Everyone posts, no duplicates -
          // the circle copy wins (it is live, e.g. my fresh upload).
          final Map<String, QueryDocumentSnapshot> postsById = {
            if (!fromServer)
              for (final d in _posts.docs.value) d.id: d,
            for (final d in circleDocs) d.id: d,
          }..removeWhere((id, _) => deleted.contains(id));
          final ownDocs = postsById.values.toList();
          final repostDocs = fromServer
              ? const <QueryDocumentSnapshot<Map<String, dynamic>>>[]
              : _reposts.docs.value
                  .where((d) =>
                      !deleted.contains(
                          (d.data()['originalPostId'] as String?) ?? '') &&
                      // 1 Dec 2026: shares of old Cloudinary videos.
                      !isDeadVideoUrl(d.data()['videoUrl']))
                  .toList();
          // S2: the server list (Everyone posts + reposts).
          final List<ServerFeedItem> serverItems = fromServer
              ? _server.items.value
                  .where((s) =>
                      !deleted.contains(s.postId) &&
                      (s.isRepost || !postsById.containsKey(s.id)))
                  .toList()
              : const <ServerFeedItem>[];

          // Combine original posts with shared videos (reposts) into
          // one newest-first feed, so a video someone shares shows up
          // at home for their followers/friends to see too.
          final List<_FeedItem> feedItems = [
            // Posts still being encoded by Bunny are only shown to
            // their uploader (who plays them from the local file).
            ...ownDocs
                .where((d) => isVideoVisibleTo(d.data() as Map<String, dynamic>,
                    FirebaseAuth.instance.currentUser?.uid))
                .map((d) => _FeedItem.post(d)),
            ...repostDocs.map((d) => _FeedItem.repost(d)),
            ...serverItems.map((s) => _FeedItem.server(s)),
          ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          // Never show posts/reposts from accounts you've blocked,
          // regardless of which tab is active.
          final List<_FeedItem> unblockedItems = _blockedIds.isEmpty
              ? feedItems
              : feedItems.where((item) {
                  final String posterId = (item.isRepost
                          ? item.sharedByUserId
                          : item.originalUserId) ??
                      '';
                  if (_blockedIds.contains(posterId)) return false;
                  // A repost of a blocked user's original video should
                  // also be hidden.
                  if (item.isRepost &&
                      _blockedIds.contains(item.originalUserId)) {
                    return false;
                  }
                  return true;
                }).toList();

          // Videos I reported leave the feed the next time it starts
          // over (see _hiddenReported) - reposts of them too.
          final List<_FeedItem> unreportedItems = _hiddenReported.isEmpty
              ? unblockedItems
              : unblockedItems
                  .where((item) => !_hiddenReported.contains(item.postId))
                  .toList();

          // On the Following tab, keep only videos from accounts you
          // follow - either the original poster, or whoever shared it.
          final List<_FeedItem> visibleItems = _followingOnly
              ? unreportedItems.where((item) {
                  if (item.isRepost) {
                    return _followingIds.contains(item.sharedByUserId);
                  }
                  return _followingIds.contains(item.originalUserId);
                }).toList()
              // 21 Nov 2026: For You = Fly Mix (unseen first,
              // fresh + liked a bit higher, a different mix every
              // app start); Following stays newest first.
              : _mixed(unreportedItems);

          // Every 5 real videos swiped, insert a YouTube-style "Shorts
          // shelf" page: a horizontal strip previewing a few of the
          // upcoming shorts, so the user can jump straight to one
          // instead of swiping through everything in between.
          final _FeedSlots slots = _FeedSlots(visibleItems);

          // Get a head start on the next two videos so even several
          // fast swipes in a row (before onPageChanged has caught up)
          // stay smooth, matching TikTok/Facebook's feel, instead of
          // just the very first swipe.
          // 20 Nov 2026 (Instant Start): remember the first video -
          // the next launch starts loading it at once (LaunchVideo).
          // (Not preloaded here: the first page loads it itself, and
          // a preload on every rebuild would download the video that
          // is already playing a second time.)
          if (visibleItems.isNotEmpty && !_followingOnly) {
            // Fly Mix: next time start with a video I have NOT
            // watched yet (not today's first one) - it is put first
            // and loaded at once on the next launch.
            final Set<String> seenIds = WatchedVideos.watched.value;
            final _FeedItem nextFirst = visibleItems.skip(1).firstWhere(
                (i) => !seenIds.contains(i.postId),
                orElse: () => visibleItems[0]);
            LaunchVideo.remember(nextFirst.videoUrl);
            LaunchVideo.settle({
              for (final _FeedItem i in visibleItems.take(3)) i.videoUrl,
            });
          }
          if (visibleItems.length > 1) {
            VideoPreloadCache.preload(visibleItems[1].videoUrl);
          }
          if (visibleItems.length > 2) {
            VideoPreloadCache.preload(visibleItems[2].videoUrl, extra: true);
          }

          if (feedItems.isEmpty) {
            // S1: the first page failed (no internet) - say so and
            // let the person try again.
            if (!fromServer &&
                _posts.error != null &&
                _reposts.docs.value.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Could not load videos.\nCheck your connection.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _refresh,
                      child: const Text('Try again',
                          style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
              );
            }
            return const Center(
              child: Text(
                'No posts yet. Be the first to upload!',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          // W1: For You leaves out what I watched and my own videos - if
          // nothing is left, the feed below is just the "all caught up"
          // page (endPages), under the normal header (tabs / search /
          // stories stay), and pull-down on it looks for new videos.
          // 30 Nov 2026: was an early return here that also hid the
          // header - Ko could not switch to Following.

          // S1: too few videos left to swipe -> next page on our own.
          _maybeAutoLoad(visibleItems.length);
          // W2: few unwatched videos left -> the Worker's next page.
          if (!_followingOnly) _maybeLoadMoreServer();
          // W1: For You ends with the "all caught up" page.
          final int endPages = _followingOnly ? 0 : 1;

          // Header (search bar/tabs/bell/stories/live) gets its own
          // fixed area at the top, and the video feed gets the rest -
          // Column, not a Stack overlay, so the two never overlap:
          // Stories/search always have their own space, and the video
          // never renders underneath them.
          return Column(
            children: [
              // 21 Nov 2026: the header (tabs + stories) sits on the
              // live sky of the phone's local time (live_sky.dart) -
              // from the very top of the screen, fading into the
              // video below.
              Stack(
                children: [
                  const Positioned.fill(child: LiveSkyGlow()),
                  SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _feedTab('Following', true),
                                    const SizedBox(width: 10),
                                    Container(
                                      width: 1,
                                      height: 14,
                                      color: Colors.white24,
                                    ),
                                    const SizedBox(width: 10),
                                    _feedTab('For You', false),
                                  ],
                                ),
                              ),
                              Positioned(
                                left: 12,
                                top: 0,
                                child: GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SearchScreen(),
                                    ),
                                  ),
                                  child: const Icon(Icons.search,
                                      color: Colors.white, size: 26),
                                ),
                              ),
                              Positioned(
                                right: 12,
                                top: 0,
                                child: _NotificationBell(),
                              ),
                            ],
                          ),
                        ),
                        const StoriesBar(),
                        const LiveBadgeBar(),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                ],
              ),
              Expanded(
                // 30 Nov 2026 (W1): an empty For You is NOT this text -
                // it goes to the PageView below, which then has only the
                // "all caught up" page (pull down there = new videos).
                child: visibleItems.isEmpty && _followingOnly
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'Nothing here yet.\n'
                            'Follow some accounts and their videos '
                            'will show up here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    // S1: pull down on the first video = newest
                    // videos + a new mix.
                    : RefreshIndicator(
                        color: Colors.redAccent,
                        backgroundColor: Colors.black87,
                        notificationPredicate: (n) => n.depth == 0,
                        onRefresh: _refresh,
                        child: PageView.builder(
                          controller: _pageController,
                          scrollDirection: Axis.vertical,
                          itemCount: slots.length + endPages,
                          onPageChanged: (index) {
                            // Track whether the feed is scrolled to its
                            // very first video, for the Back-button
                            // scroll-to-top behavior in
                            // MainNavigationScreen.
                            homeFeedAtTop.value = index == 0;
                            // Hide MainNavigationScreen's bottom bar
                            // while swiping down to later videos, bring
                            // it back the moment the swipe direction
                            // reverses - Facebook-style.
                            if (index > _lastPageIndex) {
                              homeFeedScrollingDown.value = true;
                            } else if (index < _lastPageIndex) {
                              homeFeedScrollingDown.value = false;
                            }
                            _lastPageIndex = index;
                            // S1: near the end -> load the next page.
                            if (index >= slots.length - kFeedLoadMoreAhead) {
                              _loadMore();
                            }
                            // W2: few videos I have not watched left ->
                            // the Worker's next page (For You).
                            if (!_followingOnly) _maybeLoadMoreServer();
                            // Preloading only makes sense for actual
                            // videos - a shelf slot has no single video
                            // of its own.
                            final _FeedItem? current = slots.itemAt(index);
                            if (current == null) return;
                            final Set<String> keep = {current.videoUrl};
                            final _FeedItem? next = slots.itemAt(index + 1);
                            if (next != null) {
                              keep.add(next.videoUrl);
                              VideoPreloadCache.preload(next.videoUrl);
                            }
                            // Also start the one after that - by the time
                            // the person lands on `next`, this one is
                            // already partway loaded too, so back-to-back
                            // fast swipes don't hit a spinner.
                            final _FeedItem? nextNext = slots.itemAt(index + 2);
                            if (nextNext != null) {
                              keep.add(nextNext.videoUrl);
                              VideoPreloadCache.preload(nextNext.videoUrl,
                                  extra: true);
                            }
                            final _FeedItem? prev = slots.itemAt(index - 1);
                            if (prev != null) {
                              keep.add(prev.videoUrl);
                              VideoPreloadCache.preload(prev.videoUrl,
                                  extra: true);
                            }
                            VideoPreloadCache.evictExcept(keep);
                          },
                          itemBuilder: (context, index) {
                            // W1: after the last video I have not
                            // watched - "You're all caught up".
                            if (index >= slots.length) {
                              return const _CaughtUpEnd();
                            }
                            final List<int>? shelfRealIndices =
                                slots.shelfAt(index);
                            if (shelfRealIndices != null) {
                              return _ShortsShelfPage(
                                entries: shelfRealIndices
                                    .map((i) => MapEntry(i, visibleItems[i]))
                                    .toList(),
                                onTapItem: (realIndex) {
                                  _pageController.animateToPage(
                                    slots.displayIndexForReal(realIndex),
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                },
                              );
                            }

                            final item = slots.itemAt(index)!;

                            // key includes the doc id (post id for own
                            // posts, repost id for reposts) so Flutter
                            // doesn't reuse a _VideoPostItem's State for
                            // a different feed entry, even when the same
                            // video appears twice (once as someone's
                            // original post, once as a repost).
                            return _VideoPostItem(
                              key: ValueKey(item.feedKey),
                              postId: item.postId,
                              userId: item.originalUserId,
                              videoUrl: item.videoUrl,
                              caption: item.caption,
                              userEmail: item.userEmail,
                              reactionCount: item.reactionCount,
                              videoType: item.videoType,
                              onVideoEnd: () => _goToNextVideo(slots.length),
                              repostNote: item.isRepost ? item.note : null,
                              repostByName:
                                  item.isRepost ? item.sharedByName : null,
                              repostByUserId:
                                  item.isRepost ? item.sharedByUserId : null,
                              repostByPhoto:
                                  item.isRepost ? item.sharedByPhoto : null,
                              videoSpeed: item.videoSpeed,
                              filterType: item.filterType,
                              blurBackground: item.blurBackground,
                              textOverlays: item.textOverlays,
                              effectsBaked: item.effectsBaked,
                              // Tapping opens the same video full-screen,
                              // starting right on this item.
                              onTapToExpand: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FullScreenVideoScreen(
                                    items: visibleItems,
                                    initialIndex: slots.realIndexAt(index) ?? 0,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
