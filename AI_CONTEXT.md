# Fly — AI Assistant Context File

> **Purpose of this file:** If you are an AI assistant helping with this project,
> read this file first. It gives you the full picture of the app, the tech stack,
> the coding conventions, and where every file lives. To edit any file, fetch its
> **current** content from the raw GitHub URL (pattern below), then reply with a
> **full-file rewrite** (not a diff).
>
> _Last major update: 26 Sep 2026 (photo-story effects, story music, sound
> copyright safeguards, full Firestore rules, Bunny upload fixes + "video
> ready" webhook). Sections marked **(Sep 2026)** describe that batch._
> _Latest: 14-15 Nov 2026 - GPUPixel camera ready for prod (both flavors,
> licence note + To-do "GPUPixel camera on prod") and Settings ->
> Open-source licenses - **both on prod since 15 Nov 2026**
> (`Fly-bn263190102.apk`); see the 14 Nov and 15 Nov entries after
> "11-14 Nov 2026". Open: gpupixel issue #253 before Play._
> _Since 15-16 Nov 2026: camera effects are built in the separate **Fly
> Lab** app first (repo `fly-lab`, LAB_NOTES.md) - see the 15-16 Nov
> entry._
> _19 Nov 2026: Fly Lab paused (Fly app first); new **"Fly Dock"** bottom
> bar + owner-only **"who reacted"** sheet + **private reactions** (rules
> + Worker live on both; migration run on DEV only) on DEV - prod later in
> one release, see the 19 Nov "PROD RELEASE CHECKLIST"._
> _20 Nov 2026: view numbers come from `post.viewCount` and the opt-in
> **View history** ("who viewed my video") works on DEV. 21 Nov: profile
> grids are airplane windows with a gold "passport stamp" on watched
> videos, and Home's header sits on the live "Your sky" (DEV). Late 21
> Nov: **"Fly Mix"** - For You is no longer newest-first; it is mixed
> once per app start (unwatched first, fresh + popular + random), DEV.
> Ko asked about millions of users + cost -> To-do "Scale plan 2". 22 Nov:
> **S1 done on DEV** - Home / For You / Following and SingleVideoScreen load
> in PAGES with .get() (`feed_pager.dart`), no live list any more. **S1b
> done on DEV** - comment / share / save numbers live on the post
> (`commentCount` / `shareCount` / `saveCount`), lists no longer
> downloaded; prod migration is in the PROD RELEASE CHECKLIST. 23 Nov:
> S1b rules + Worker ALSO deployed on prod (Ko). **S4 (app part) done on
> DEV** - "data saver": on mobile data videos never pull 720p (capped
> local HLS playlist WITH audio), only the next video is preloaded, story
> files are not prefetched. **23 Nov night: PROD RELEASE DONE**
> (`Fly-bn263272151.apk`) - every DEV item above is live on prod, prod
> migrations ran, rules tightened on both projects (see the 23 Nov 22:53
> entry). 23 Nov 23:44 - 24 Nov 00:45: **Saved screen "Remove" now does
> saveCount -1, on DEV and PROD** (`Fly-bn263272357.apk` on A and B),
> `saves` delete rule tightened on BOTH projects, prod `/migrate-counts`
> re-run (see the 24 Nov 00:45 entry). Nothing from the 23 Nov prod
> release is open any more. 24 Nov 01:06: Bunny checked - prod Stream
> library is ALREADY on the High Volume tier, no card / no limit for now
> (see the 24 Nov 01:06 entry). 26 Nov 23:52: **S2 (server-made For You,
> Worker + KV) confirmed on DEV** (`FlyDev-bn263302308.apk`, see the 26 Nov
> 23:52 entry). 28 Nov 00:35: **S2 also on PROD** (`Fly-bn263312303.apk`
> on A and B, KV `fly-feed`, Cloudinary videos left out of the list - see
> the 28 Nov 00:35 entry). Scale plan 2: S1, S1b, S2, S4 done; S3 (hot
> counters) open. 1 Dec 13:30: **"never show a watched video again"
> (W1 + W2 + W3) confirmed on DEV** (`FlyDev-bn263351306.apk`) and **on
> PROD** (`Fly-bn263351335.apk` on A and B, prod Worker deployed, D1
> `seen` filling) - see the 1 Dec 13:30 and 14:00 entries. 1 Dec 15:03:
> **old Cloudinary videos hidden everywhere** (feeds, Shorts, own and
> other profiles, reposts; data NOT deleted) - DEV `FlyDev-bn263351424.apk`
> and PROD `Fly-bn263351446.apk` on A and B, see the 1 Dec 15:03 entry.
> 1 Dec 20:25: **Delete account now also deletes my D1 `seen` rows**
> (Worker `/seen-clear`, both Workers deployed) + **account switch shows
> the right watched list** - DEV `FlyDev-bn263351611.apk`, PROD
> `Fly-bn263351703.apk`, see the 1 Dec 20:25 entry. 1 Dec 23:28: **S3
> hot counters (views) DONE on DEV and PROD** - viewCount is counted in
> D1 by the Worker and added to the post in batches; DEV
> `FlyDev-bn263352100.apk`, PROD `Fly-bn263352244.apk`, rules published
> on both, see the 1 Dec 23:28 entry. Scale plan 2: S1, S1b, S2, S3
> (views), S4 done; reactions still +1 per tap (S3b, only if needed)._
> _2 Dec 2026 00:18: **bug hunt** - Ko asked for weaknesses / bugs only
> (Play checklist postponed). 9 bugs found, listed in §6 To-do "Bug hunt
> 2 Dec 2026". **Bug 2 FIXED** (post owner could set any count / hand
> the post to another userId / swap a checked video) - `firestore.rules`
> only, published on fly-dev AND aung-1756e, tested by Ko on both apps,
> no APK. See the 2 Dec 00:18 entry. 2 Dec 03:44: **B1 step 1 (app)
> confirmed on DEV** (`FlyDev-bn263360319.apk`) - no new email anywhere,
> new accounts named `flyer######`, plus 2 old sign-up bugs fixed (no
> name / no push token after Sign out -> Sign up). See the 2 Dec 03:44
> entry. 2 Dec 14:14: **B1 step 2 (Worker) done on DEV** (fly-dev-worker
> deployed, /feed no longer sends `userEmail`, `/migrate-emails` run -
> see the 2 Dec 14:14 entry). PROD (Worker live check + deploy, APK,
> migration) Ko does later. Then step 3 (rules). 2 Dec 15:28: **B4 + B3
> FIXED on DEV** (`FlyDev-bn263361439.apk`) - see the 2 Dec 15:28 entry.
> 2 Dec 16:22: **B5 FIXED on DEV** (Worker only, daily view cap) - see the
> 2 Dec 16:22 entry. 2 Dec 16:47: **B6 FIXED on DEV** (Worker only,
> upload cap) - see the 2 Dec 16:47 entry. 2 Dec 20:58: **B10 FIXED on
> DEV** (`FlyDev-bn263362011.apk`) - see the 2 Dec 20:58 entry. 2 Dec
> 21:56: **B8 FIXED on DEV** (rules only; PROD publish not yet) - see the
> 2 Dec 21:56 entry. 2 Dec 22:59: **B7 FIXED on DEV**
> (`FlyDev-bn263362221.apk`) - see the 2 Dec 22:59 entry. Ko asked for
> **B11** (a repost whose video is gone shows an empty, unplayable video -
> must say WHY). 3 Dec 01:05: **B11 FIXED on DEV**
> (`FlyDev-bn263362350.apk`, rules + Worker deployed on DEV) - see the
> 3 Dec 01:05 entry. 3 Dec 01:52: **B12 FIXED on DEV**
> (`FlyDev-bn263370122.apk`, app only) - the owner can change who can
> watch a posted video (••• menu), and the upload cap shows a friendly
> line; see the 3 Dec 01:52 entry. 3 Dec 03:12: **ALL bug-hunt fixes
> are on PROD** (prod Worker deployed, `Fly-bn263370225.apk`,
> `/migrate-emails` run, B1 step 3 + B8 + B11 rules published on BOTH
> projects) - see the 3 Dec 03:12 entry. Only B9 (coins) is left._
> _4 Dec 00:05: **Live safety** started (Ko: no nudity / sexual content on
> Live, before coins become money). **L5 FIXED on DEV** (banned / closed
> accounts can't go live - Worker + rules + app, `FlyDev-bn263372116.apk`)
> - see the 4 Dec 00:05 entry and the "Live safety" plan in §6 To-do.
> 4 Dec 00:58: **Live screen fixes FIXED on DEV** (X button covered by
> the coin badge -> couldn't leave a live; new "take-off" comments with
> photo + name; ban checked before the camera prompt) - see the 4 Dec
> 00:58 entry. 4 Dec 17:40: **L-AI FIXED on DEV** (the host's camera is
> checked by AI every 15 s; nudity twice -> live ends + 24 h Live pause) -
> see the 4 Dec 17:40 entry. 4 Dec 23:38: **Live beauty + sharper live
> video FIXED on DEV** (auto smooth / fair skin + auto light, H.264
> hardware encoder, one 720p stream) - see the 4 Dec 23:38 entry.
> 5 Dec 20:54: **L1 FIXED on DEV** (first live: Live Guidelines + "I am 18
> or older" -> I agree, saved once on the users doc) - see the 5 Dec 20:54
> entry. 5 Dec 23:46: **L2 + L3 FIXED on DEV** (viewer ⚑ Report; 3
> different viewers report nudity / child safety within 5 min -> live
> ends + 24 h pause) + old comments no longer show in a new live + 4G
> video (1.6 Mbps / 24 fps, "Weak connection" pill) - see the 5 Dec 23:46
> entry. 6 Dec 00:30: **ALL Live work RELEASED TO PROD** (APK bn263392353
> -> livekit-token-worker -> aung-1756e rules) - see the 6 Dec 00:30
> entry. 6 Dec 23:47: **Live AI stricter on DEV** (frame every 5 s, first
> after 1 s; SURE nudity / sexual-minors ends the live at once) - see the
> 6 Dec 23:47 entry; **on PROD 7 Dec 2026** (APK bn263402358 +
> livekit-token-worker). 8 Dec 00:11: **L4 FIXED on DEV** (📡 Live tab on
> /admin, Worker only) - see the 8 Dec 00:11 entry; **on PROD 8 Dec
> 00:16** (livekit-token-worker deployed, PROD /admin shows 📡 Live 0).
> **Live safety L1-L5 + L-AI all DONE on DEV + PROD.** 8 Dec 00:29:
> **server AI check on `/upload-image` FIXED on DEV** - see the 8 Dec
> 00:29 entry (old Cloudinary videos were already hidden on 1 Dec - not
> a to-do); **on PROD 8 Dec 22:41** (livekit-token-worker deployed, test
> variable deleted on DEV, a normal PROD picture uploads OK). Next: Play
> prep, then Photo posts (ideas in Future ideas)._
> _Latest small update: 1 Oct 2026 — chat photos/voice notes moved from
> Cloudinary to Bunny Storage; chat streams built once; note on networks
> that can't reach Firestore; Messenger-style Sent/Delivered/Seen and
> message reactions (`chat_delivery_service.dart`); AGP 8.9.1 → 8.11.1;
> chat message push (notification + "Delivered" with Fly closed) and
> tappable in-app notifications; comment/reaction notifications open the
> video (`PostFromNotificationScreen`); story replies push too._
> _2 Oct 2026: §2 and §7 rewritten as the exact working loop Ko wants
> every new chat to follow._
> _3 Oct 2026: public account-deletion page for Google Play (Worker
> `GET /delete-account` + `POST /delete-request` → `deletionRequests`);
> Bunny recharged ($10); scale-proofing plan added to the To-do list._
> _4 Oct 2026: **Friends, step 1 of 4** (confirmed on two phones) - Friends
> are now separate from Followers, like Facebook: Add Friend → Requested →
> Respond (Confirm/Delete) → Friends ✓, `friend_service.dart`,
> `users/{uid}/friendRequests` + `users/{uid}/friends`, new rules. Chat and
> calls are NOT locked to friends yet (step 3) - see the To-do list._
> _4 Oct 2026 (later): **Friends step 2** (confirmed) - Friend Requests
> screen (`friend_requests_screen.dart`, Confirm/Delete on each row),
> opened from a people icon with a count badge at the top of Messages; a
> `friend_request` notification now opens that screen. No rules change._
> _4 Oct 2026 (Friends step 3, confirmed on two phones): **only friends
> can message or call.** Profile shows a 🔒 "Become friends with X to
> message and call" pill instead of Message/call; a chat thread with a
> non-friend stays readable but swaps the input for an Add Friend /
> Cancel request / Confirm banner and hides the call buttons; story
> replies are friends-only (reactions still open to all). Rules:
> `areFriends(roomId)` on `chats` create/update, `messages` create and
> calls going to 'ringing'. `FriendService.loaded` avoids flashing the
> "not friends" UI before the list arrives._
> _4 Oct 2026 (Friends step 4 = scale-proofing (a), confirmed on two
> phones): **Messages no longer streams the whole `users` collection.**
> It lists only my chats (newest message/call first, last-message preview
> and time, tap → thread, avatar → profile), an "Online now" strip of
> online FRIENDS and a "Suggested" list of friends I haven't chatted with
> (Say hi 👋). Profiles come from a per-uid live `_ProfileCache`
> (ValueNotifiers, no flicker). No rules change._
> _4 Oct 2026 (afternoon, confirmed on two phones): **friend request
> phone notifications, Facebook style.** New Worker route
> `POST /friend-push` (deployed) - the Worker checks the request /
> friendship really exists, finds the receiver's fcmToken and the
> sender's name/photo itself. The phone notification shows the sender's
> photo and, for a request, CONFIRM / DELETE buttons; tapping opens
> Friend Requests / the profile. In-app 🔔 Notifications rows for a
> request have inline Confirm / Delete, and repeats per person collapse
> to the newest. Lesson: a push "not showing" was Phone B still on the
> old APK - always install on BOTH phones._
> _4 Oct 2026 (evening, confirmed on two phones): **Firebase moved to
> the Blaze plan** (budget alert ~25 MYR - an email only, it does NOT cap
> spending). **Search moved to Cloudflare D1** (database `fly-search`,
> Worker binding `SEARCH_DB`, secret `SEARCH_ADMIN_TOKEN`): new Worker
> routes `/search`, `/search-sync-me`, `GET /search-backfill`; the Bunny
> webhook indexes posts when ready; the app (`search_service.dart`) gets
> ~20 IDs and reads only those docs from Firestore. "ung" finds "Aung",
> `#tags` and caption words work. Backfill done: 7 users, 48 posts._
> _4 Oct 2026 (night, confirmed on two phones): **Recent searches**,
> TikTok/Facebook style - Search no longer shows a video grid before
> typing; it shows my recent accounts (photo + name) and words (🕐 / #),
> saved with the account in ONE doc `users/{uid}/private/searchHistory`
> (new owner-only `private` rule) + a phone copy. `search_history.dart`._
> _4 Oct 2026 (late, confirmed on two phones): **unread chats** - the
> sender adds `unread.<receiver>: increment(1)` to the chat doc (chat
> send + story reply); opening / reading the thread sets my
> `unread.<me>` back to 0; the Messages list shows bold name/preview,
> a pink time and a Fly-gradient count pill (9+). New rule: anyone in
> the room may reset only their OWN unread to 0, even after unfriending._
> _4 Oct 2026 (late, confirmed): **unread badge on the bottom-bar Chat
> icon** - total of my `unread.<me>` across chats (blocked skipped), from
> the chats listener that already runs; no extra reads._
> _4 Oct 2026 (late, confirmed with a throw-away test account): **delete
> account cleans up social data** - friends (both sides), incoming friend
> requests, blocks + mirrors, saved, notifications, search history, and
> (via the Worker's `/search-sync-me`, called before `user.delete()`) my
> name + posts in D1 search. Requests I SENT are dropped by the
> receiver's Friend Requests screen once my user doc is gone._
> _5 Oct 2026 (confirmed on two phones): **Trending on Fly** - Search
> shows the top 8 words different people searched in the last 7 days
> under "Recent" (rank, top 3 in pink, tap = search). New Worker routes
> `/search-log` (counts a word once per person per day, only if it finds
> a video, max 30 per person per day) and `/search-trending` (cached 10
> min); new D1 table `search_hits`. Words count only on a real search
> (search button, recent/trending tap, opening a video), not typing._
> _5-6 Oct 2026 (part A confirmed on two phones): **dev / prod split** -
> the app now builds in two flavors. **prod** = `com.aungdev.fly`, label
> "fly", Firebase `aung-1756e`, Worker `livekit-token-worker` (nothing
> changed for real users). **dev** = `com.aungdev.fly.dev` ("Fly Dev",
> installs next to the real app, red DEV ribbon), Firebase **`fly-dev-58b29`**
> (Spark/free, Email/Password, Firestore `(default)` nam5, same rules),
> Worker `fly-dev-worker` (part B, see below).
> Build: `flutter build apk --release --flavor prod` / `--flavor dev` ->
> `app-prod-release.apk` / `app-dev-release.apk` (the old
> `app-release.apk` name is gone). See `lib/app_config.dart`._
> _6-7 Oct 2026 (part B confirmed on two phones): **Fly Dev has its own
> backend** - Cloudflare Worker **`fly-dev-worker`** (same code as
> livekit_token_worker.js, 12 secrets, D1 **`fly-search-dev`** bound as
> SEARCH_DB), its own Bunny Stream library **`fly-dev` (771031, CDN
> `vz-6cc91834-d0e.b-cdn.net`)** with webhook -> fly-dev-worker, its own
> LiveKit API key (same LiveKit project) and Firebase service account
> from fly-dev-58b29. Photos share the prod Storage zone. Search, upload,
> friends, chat and calls all work in Fly Dev; prod unchanged.
> **Security note:** two Bunny values were briefly saved as plain
> Variables and shown in a screenshot, so on 6 Oct 2026 the Bunny
> **Storage password was rotated** (prod `livekit-token-worker` AND
> fly-dev-worker updated, prod photo upload re-tested OK) and the dev
> library API key was rotated. Lesson: in Cloudflare's "Add variable"
> form tick **Secret** on every row before deploying; tell Chrome
> "Never" to save Cloudflare forms (its autofill once pasted an old
> secret into a value box)._
> _8-9 Oct 2026 (confirmed on the phone): **Fly Dev videos fixed.**
> Symptom: in Fly Dev a new video played right after upload (local
> file), but after reopening the app it showed "Processing video..." and
> after 30 min "Couldn't load - tap to retry". Cause: the phone still had
> an APK built from **part A** code (6 Oct, `74b7611`), where
> `upload_screen.dart` hardcoded the **prod** CDN host
> (`vz-a6ab9346-730`) while the dev Worker uploaded to the **dev**
> library 771031 - so every post pointed at a URL that 404s. Part B
> (`cb6cc65`) already switched it to `AppConfig.bunnyStreamCdnHost`; the
> code was right, the installed APK was old. The part-A build also had
> the DEV ribbon, so the ribbon alone can't tell builds apart. Fix:
> `flutter clean` → rebuild `--flavor dev` → check the APK really has
> the dev host (see §7 step 5) → copy it under a unique name
> (`FlyDev-8Oct-v2.apk`) → uninstall + install. Also done that day on
> fly-dev: Worker `BUNNY_WEBHOOK_TOKEN` + 3 Firebase service-account
> secrets re-added (`/bunny-webhook` test OK), 3 composite indexes
> (posts videoType+createdAt, reposts videoType+createdAt, posts
> hashtags+createdAt). Still open: see To-do 0b._
> _9 Oct 2026 (confirmed): **Bunny fly-dev Webhook URL set** (->
> `fly-dev-worker/bunny-webhook?token=...`). New Fly Dev posts now flip
> to `videoReady: true` after encoding and show for other accounts too.
> Posts uploaded before this stayed `videoReady: false` (no webhook ever
> fired for them). Same evening: those old Fly Dev test posts (prod-host
> URLs / stuck `videoReady: false`) were deleted in the app (Profile ->
> long-press -> Delete; their Bunny files in library 771031 were left
> alone - tiny, and deleting in Bunny risks touching the prod library),
> and **Fly Dev search confirmed**: a new account shows up in Search
> after it opens the app once (`syncMe()` -> `/search-sync-me`, which
> needed the fly-dev Firebase secrets fixed on 8 Oct)._
> _9 Oct 2026 (confirmed on two phones in Fly Dev): **home_screen.dart
> split, step 1** - 21 visual/animation widgets moved unchanged into
> `lib/screens/home/home_fx_widgets.dart` (a `part` of home_screen.dart,
> ~790 lines out). Tested: first-frame cover, bell, comment/share
> icons, orbit ring, like badge, reaction picker + flying emoji, comment
> spotlight and reaction burst from notifications. See §4._
> _10 Oct 2026 (confirmed on two phones in Fly Dev): **home_screen.dart
> split, step 2** - everything about comments moved unchanged into
> `lib/screens/home/home_comments.dart` (~1,110 lines: `_CommentsSheet`,
> `_CommentTile`, `_ReplyTile`, `_ReactionSummary`, `_HiddenCommentTag`,
> `_isCommentVisibleTo`, `_visibleCommentCount`). home_screen.dart is now
> ~5,260 lines (was ~7,160 before step 1). Tested: open sheet, comment,
> reply, react, hide, delete, spotlight from a notification._
> _11 Oct 2026 (confirmed on two phones in Fly Dev): **comments,
> TikTok/Facebook style** - new look for the comments sheet, a Reply
> button on every reply ("@Name", same thread), and **reply
> notifications** in the 🔔 list (comment author + person answered +
> video owner, collapsed per person/thread). Files: home_comments.dart,
> home_screen.dart, notifications_screen.dart. No rules / Worker change.
> Lesson: a build kept showing the OLD sheet until `flutter clean` -
> see §7 step 5._
> _12 Oct 2026 (confirmed on two phones in Fly Dev): **phone push for
> comments and replies** (Messenger style, works with Fly closed). After
> writing a `comment`/`reply` notification doc, the app calls the new
> Worker route `POST /activity-push` with only `{receiverId,
notificationId}`; the Worker re-reads that doc, checks it and sends an
> FCM data push; `showActivityNotification` shows it (sender photo,
> channel `activity`), a tap opens the video with the comment
> highlighted. Wallet → Push notifications got "Notifications allowed",
> **Test notification**, **Refresh log** and a last-10-pushes log
> (`recordPushDebug`). **Root cause of a long hunt:** release builds'
> resource shrinking removed `@drawable/ic_notification` (only referenced
> by name from Dart) → `PlatformException(invalid_icon)` and NO
> notification at all; fixed with `android/app/src/main/res/raw/keep.xml`
> (`tools:keep`). Also found `res/raw` had been committed as a text FILE
> (5 Oct) instead of a folder, so the Fly ringtone never shipped - now
> `res/raw/fly_ringtone.mp3`. **Prod rollout done the same evening**
> (Worker pasted into prod `livekit-token-worker`, prod build tested on
> A and B: test notification, comment + reply push, tap → video, chat
> push and Fly ringtone with Fly closed - all OK). Users need nothing
> special: the token is saved automatically after sign-in (main.dart →
> `registerAndSaveToken`, which also asks the Android notification
> permission); the Wallet "Test notification" button is only a
> diagnostic._
> _12 Oct 2026 (late, confirmed on prod): the Wallet **Push
> notifications** card (token, Test notification, log) is now hidden
> from normal users - always shown in Fly Dev; in prod a **long-press on
> the "Your balance" card** shows/hides it (`WalletScreen._showPushDebug`
> ValueNotifier, `AppConfig.isDev`). Also: VS Code `formatOnSave` was
> mangling AI_CONTEXT.md (merged list items) - turned off for markdown
> in Ko's settings; and a locked `build` folder is fixed with
> `Get-Process java, javaw | Stop-Process -Force` (see §7 step 5)._
> _13 Oct 2026 (confirmed in Fly Dev): **home_screen.dart split, step
> 3** - `_CaptionWithHashtags`, `HashtagScreen` and `_OwnerInfo` moved
> unchanged into `lib/screens/home/home_post_info.dart` (~620 lines).
> home_screen.dart is now ~4,660 lines. Tested: owner photo/name →
> profile, Follow, caption, #hashtag → grid, translate._
> _13 Oct 2026 (confirmed on two phones in Fly Dev): **home split step
> 4** - `PostFromNotificationScreen` moved unchanged into
> `lib/screens/home/home_notification_post.dart` (home_screen.dart now
> ~4,320 lines). And **comment reaction notifications**, Facebook style:
> when someone gives a NEW reaction (❤️ tap or long-press emoji) to my
> comment or reply, I get a `comment_reaction` notification ("X reacted
> 😂 to your comment: …") in the 🔔 list AND as a phone push; tapping
> opens the video with that comment's thread spotlighted. Anti-spam: only
> a new reaction (not an emoji swap), once per comment per app session,
> and the 🔔 list keeps only the newest row per person + comment. Worker
> `/activity-push` now also accepts `comment_reaction` (+ `commentText`
> in the FCM data). No rules change. **Prod rollout done the same
> evening** (prod Worker deployed, prod build tested on A and B)._
> _13 Oct 2026 (late, confirmed in Fly Dev): **home split step 5** - the
> full-screen feeds (`FullScreenVideoScreen`, `ShortsScreen` + shelf
> `_FeedSlots` / `_ShortsShelfPage` / `_ShortsShelfCard` / `_FeedItem`,
> `UserVideoFeedScreen`, `SavedVideosFeedScreen`, `SingleVideoScreen`)
> moved unchanged into `lib/screens/home/home_feeds.dart` (~1,170
> lines). home_screen.dart is now ~3,150 lines: HomeScreen +
> `_VideoPostItem`. Tested: Home → full screen, Shorts, profile feed,
> saved, single video, back._
> _14 Oct 2026 (confirmed in Fly Dev): `FullScreenVideoScreen` (Home →
> tap a video) got a round ← back button top-left, same look as the
> other feeds - it never had one (only the phone's back gesture)._
> _15 Oct 2026 (confirmed in Fly Dev): **home split step 6** -
> `_VideoPostItem` + its State moved unchanged into
> `lib/screens/home/home_video_post.dart` (~2,640 lines).
> **home_screen.dart is now ~510 lines (HomeScreen only)**, down from
> ~7,160. Plus **double-tap like** (TikTok style, never existed before):
> double-tap the video → a big ❤️ (`_DoubleTapHeart`) pops at the
> finger, and the post gets my 'like' if I hadn't reacted (never takes
> a like back). Single-tap pause now waits ~0.3s for a possible second
> tap (normal for double-tap)._
> _15 Oct 2026 (late): **prod build** with all of the above (home split
> steps 1-6, full-screen back button, double-tap like, comment reaction
> notifications) installed and tested on A and B - all OK. No Worker /
> rules change._
> _16-17 Oct 2026 (confirmed by Ko on Fly Dev and prod, no timings given):
> **new videos show to everyone at once.** (1) Bunny **Premium Encoding**
> on both libraries (`fly-dev` 771031, prod `fly-videos` 756617):
> priority queue, ~$0.05 per HD input minute; JIT OFF (Bunny Player
> only), MP4 fallback OFF, Keep original files ON, **Early-Play ON**
> (makes originals public), 360p/480p/720p, H.264 only. (2) App
> (commit `a853d02`): `isVideoVisibleTo()` in `video_upload_service.dart`
> hides only posts with `videoFailed: true` (stories use it too since
> 18 Oct, see the note below). In
> `home_video_post.dart`, if the HLS `playlist.m3u8` of a fresh post
> (< 30 min) fails, `_initializeVideo` retries ONCE with the original
> file `https://<cdn>/<videoId>/original` (`_originalFileUrl()`,
> `_useOriginal` / `_triedOriginal`); if that fails too it shows
> "Processing video..." and retries every 5s. No Worker / rules change.
> Not measured: how fast the original starts on weak phones. See To-do 00._
> _18 Oct 2026 (confirmed by Ko on Fly Dev, phones A and B): **stories
> start instantly for viewers, no spinner.** (1) Stories use
> `isVideoVisibleTo()` like posts (the old `isStoryVideoVisibleTo()` is
> gone), so a fresh video story shows to everyone at once.
> (2) `openStoryVideoPlayer(url, notEncodedYet)` in `story_screen.dart`:
> local file first, then the Bunny original file (first while
> `videoReady == false`) / HLS. (3) `StoryVideoPrefetch` (same file)
> warms up to 3 players for the first stories while the Home story bar
> is on screen. (4) NEW `story_file_prefetch.dart`: `StoryFilePrefetch`
> downloads the original file (`.../<guid>/original`, max 2 at once,
> 60 MB each, newest 30 kept, nothing older than a day, retry after
> 30 s) into `<temp>/story_cache/<guid>.mp4` and registers it in
> `LocalVideoCache`, so the viewer plays it like the poster's local
> file. Started from the story bar for up to 6 people x 3 newest video
> stories. (5) The story viewer shows its loading spinner only after
> 1200 ms (`_DelayedSpinner`). No Worker / rules change.
> **Build rule:** `pubspec.yaml` has `version: 1.0.0+1`, so every build
> must pass `--build-number` (since 2 Nov 2026 `yyDDDHHmm`, see §7 5b,
> `flutter build apk --release --flavor dev --build-number=$bn`),
> otherwise Android refuses to update the installed app. If a build
> seems not to contain a new change, run `flutter clean` and `flutter
> pub get` first (a stale build cache cost us a whole afternoon on
> 18 Oct). **Prove the APK has the change before installing it**: copy
> it to a .zip, expand it, and search `lib\arm64-v8a\libapp.so` for a
> string that only the new code has (read the file as Latin-1 and use
> `IndexOf`). The APK size is NOT a reliable check (two different builds
> had exactly the same size). If `flutter clean` prints "Failed to
> remove build", old files survive: close Android Studio / adb, run
> `cmd /c "rmdir /s /q build"`, then clean again. Never reuse the file
> name `app-dev-release.apk` when sending APKs to the phones (Drive /
> Downloads mix old and new) - copy to `FlyDev-bn<number>.apk` first._
> _18 Oct 2026 (confirmed by Ko on Fly Dev, evening): **tapping a Home
> video opens it full-screen with no white spinner.** (1) In
> `home_video_post.dart`, `_expandToFullScreen()` hands the playing
> controller to `VideoPreloadCache.adopt(url, controller)`; the
> full-screen `_VideoPostItem` claims it in `_initializeVideo` (measured
> ~41 ms, continues from the same second, no new network start). The
> Home item then clears its controller, calls
> `VideoPreloadCache.preload(url)` ~800 ms later and re-initializes
> after the full-screen route is popped (about 0.4 s on return).
> `onTapToExpand` is now a `Future<dynamic> Function()?` so the item can
> await the pop. (2) The white spinner Ko saw was `_FirstFrameCover`
> (`home_fx_widgets.dart`), which shows it while a video has not moved
> past 0:00 or is buffering. It and the "loading" spinner in
> `_VideoPostItem` now use `_FeedDelayedSpinner` (0.9 s delay, defined
> at the bottom of `home_video_post.dart`), so a normal start only shows
> the thumbnail. No Worker / rules change._
> _18 Oct 2026 (confirmed by Ko on Fly Dev, night): **TikTok-style
> background posting.** Tapping Post no longer keeps Ko on the Upload
> screen. `upload_screen.dart` `_uploadPost()` now only does the quick
> checks (video chosen, logged in, nothing else still posting, offline
> `ContentFilter` word list, borrowed-sound block, not offline), builds a
> `PostJob`, hands it to `PostUploadManager.instance.start(job)`
> (**new file `screens/post_upload_manager.dart`**), resets the form and
> pings `navigateToHomeSignal`. The manager (app-wide singleton) runs the
> whole old pipeline: caption moderation (`/moderate/text`) -> trim ->
> compress -> `uploadVideoToBunny` -> video moderation -> sound doc (only
> when "share sound") -> `posts` doc -> `LocalVideoCache.register` +
> `syncVideoReady`. Its `state` (`ValueNotifier<PostUploadState?>`) feeds
> `PostUploadPill`, drawn at the top of every tab by `_TopBars` in
> `main_navigation_screen.dart`: "Preparing..." -> "Posting... N%" ->
> "Finishing up..." -> "Posted - tap to view" (5 s; tap scrolls the feed to
> the top) or a red error with Retry (network/server errors) and a close
> button (moderation refusals have no Retry). One quiet auto-retry after 3 s
> on a connectivity error, as before. `PostJob` remembers `postDocId`,
> `bunnyVideoId` and `uploadedLocalPath`, so a Retry never uploads the
> video twice or creates a second post doc. Only ONE post at a time
> (`PostUploadManager.isBusy`); a second Post says "Your previous video is
> still posting". The presence foreground service keeps the process alive
> if the app goes to the background (not tested on many phones). Borrowed
> sound is still blocked; `_buildSoundUrl`/`_publicIdFromUrl` stay in
> upload_screen.dart (`unused_element` ignored) and `_selectedSoundSourceUrl`
> / `_selectedSoundStartOffset` are now write-only (analyze `unused_field`
> warnings, harmless). Possible polish: remove the unneeded
> `flutter/foundation.dart` import in post_upload_manager.dart, show a
> thumbnail in the pill, allow a queue of posts. No Worker / rules change._
> _19 Oct 2026 (confirmed by Ko on Fly Dev, phones A and B): **new posts
> are searchable at once.** Before, a post only entered Search (D1) when
> Bunny's webhook said the video was encoded, and `search_service.dart`
> still hid `videoReady == false` posts from other people (an old rule that
> Early-Play had made wrong). Now `PostUploadManager` calls
> `SearchService.indexPost(postId)` right after the `posts` doc is written
> -> Worker **`POST /search-index-post {postId}`** (new route; the Worker
> reads `posts/{postId}` from Firestore itself, indexes it only if the
> verified caller is its `userId` owner and the video has not failed, via
> `searchUpsertPost`). The Bunny webhook still indexes too (safety net;
> the upsert only writes when caption/tags changed). Search results are now
> filtered with `isVideoVisibleTo` like the Home feed. **Worker changed ->
> deploy BOTH Workers** (`fly-dev-worker` and `livekit-token-worker`).
> Burmese: the D1 trigram index finds any Unicode Burmese text of 3+
> characters (tested with SQLite; Ko confirmed `အောင်နိုင်` finds the post
> on the phone that posted it). Known limits: a 1-2 character query only
> matches name / hashtag PREFIXES, never caption text; and Zawgyi-encoded
> text does not match Unicode text (a post typed in Zawgyi is not found by a
> Unicode keyboard and vice versa) - if Ko reports Burmese searches that
> fail between two phones, the fix would be converting Zawgyi -> Unicode
> before indexing and before searching._
> _20 Oct 2026 (confirmed by Ko on Fly Dev, two phones): **Search "Stage 1"
> - Burmese Zawgyi/Unicode + typo tolerance, all inside the Worker (no new
> server).** `cloudflare/livekit_token_worker.js` now has a "Myanmar text
> tools" section: Google's Myanmar Tools (Apache-2.0, `myanmar-tools` 1.2.0
> - Zawgyi detector model + Z2U rules copied unchanged, runner ported to
> plain JS, notice kept in the file). `searchNormalizeIndex()` (Zawgyi ->
> Unicode when the detector says >= 0.5, NFC, strip zero-width, lower case,
> medial/vowel marks in one fixed order) is applied to caption, hashtags
> and user names BEFORE they are saved in D1 (Firestore keeps the text as
> typed); `searchQueryVariants()` does the same to the typed query (when
> the detector is unsure, both readings are searched); `/search-log` uses
> `searchCanonicalTerm()` so Zawgyi and Unicode count as ONE Trending word
> (Trending shows the Unicode spelling - a Zawgyi phone sees it as boxes
> /garbage; known gap). `handleSearch`: 3+ characters = FTS5 OR of the
> query's 3-character pieces (max 24, 80 candidates by rank), then the
> Worker keeps rows that contain enough pieces (`searchNeeded`: n<=2 all,
> 3 -> 2, else half) and sorts by hits + exact-substring bonus, then
> newest; 1-2 characters = name prefix + hashtag prefix + caption
> contains (newest 3000 posts only). Client unchanged (still gets IDs).
> **After deploying this Worker, re-run `/search-backfill` (users, then
> posts) on that Worker so OLD rows are normalized;** new posts/names are
> normalized automatically. Tested with Node + SQLite (Google's mmgov
> Zawgyi->Unicode data 66/66; Zawgyi<->Unicode both ways; typos). SCALING
> LIMIT: an OR query reads many index rows (D1 rows-read cost) and short
> queries scan 3000 posts - fine while Fly is small; when users/posts grow
> a lot, move search to Meilisearch/Typesense (Stage 2) and later
> embeddings (Stage 3). Worker changed -> deploy BOTH Workers._
>
> _20 Oct 2026 (confirmed by Ko on his phone, prod Worker): **Privacy
> Policy page.** New public Worker route `GET /privacy` (alias
> `/privacy-policy`), English only, same Fly gradient/glass style as
> `/delete-account`; HTML lives in the Worker as `PRIVACY_PAGE_HTML` (a
> `String.raw` template - keep it free of backticks and `${`). Live URL:
> `https://livekit-token-worker.chakaboycom.workers.dev/privacy` - this is
> the link for Play Console -> App content -> Privacy policy. Content was
> written from the code: Email/Password login, birth date checked in the app
> only (13+, never saved), content/messages/calls/activity, camera/mic only
> when recording/calling/live, FCM token, online status, no precise
> location/contacts/ad ID, no selling data; providers Firebase, Bunny.net,
> Cloudflare (Workers + D1 search index), LiveKit; deletion within 30 days,
> backups 90 days (links to `/delete-account`); 13+ only; contact email
> `chakaboycom@gmail.com` (Ko's choice; note the in-app Copyright screen
> uses a different address, `kCopyrightContactEmail`). Update the page (and
> its "Last updated" date) whenever the app starts collecting something new
> (location, ads, analytics...). Not linked inside the app yet._
>
> _21 Oct 2026 (confirmed by Ko on Fly Dev): **`FriendService.instance
> .start()` now also runs in `MainNavigationScreen.initState`** (next to
> `BlockService.start()`), so my friends / incoming requests load as soon as
> the app opens instead of when the first screen that needs them appears.
> The other `start()` calls (profile, Messages, chat, story viewer) stay -
> it is safe to call many times. App-only change, no Worker / rules change.
> Still open from the Friends leftovers: the Worker's `/call-push` and
> `/chat-push` don't check friendship (rules already block it - cleanup)._
>
> _21 Oct 2026 (confirmed by Ko on Fly Dev, phones A and B): **text
> moderation, step 1 of 3 - checked BEFORE saving, Burmese Zawgyi/Unicode
> too.** New Worker route **`POST /moderate-text {text, kind}`** ->
> `{ok}` / `{ok: false, reason: 'language'|'spam'|'reserved'}` (section
> "Text moderation" in the Worker; never says WHICH word matched).
> English per WORD (`MOD_EN_ANYWHERE` / `_PREFIX` / `_EXACT` /
> `_SQUEEZED` / `_PHRASES`) - so "spicy", "Scunthorpe", "Dickson" pass -
> with NFKC (fancy letters), leetspeak, `f u c k`, stretched letters;
> Burmese `MOD_MY_BLOCK` found after Zawgyi->Unicode (both readings when
> the detector isn't sure), spaces/dots/emoji/zero-width between letters
> ignored, only on a syllable boundary (`ခွေးကောင်း` = "good dog" passes,
> `ခွေးကောင်` is blocked), never inside `MOD_MY_ALLOW` (ကုလားထိုင် chair,
> ကုလားပဲ, ကုလားအုတ်, ကုလားကာ, မတ်စောက်, တောင်စောက်); Telegram/WhatsApp/
> short links = spam; names also refuse URLs, 8+ digit numbers and
> "Fly Official/Team/Support/Staff", "admin", "moderator", plain "Fly".
> App: NEW **`lib/screens/moderation_service.dart`**
> (`ModerationService.checkText(text, ModerationKind.x)` = on-device
> `ContentFilter` first, then the Worker, 6 s timeout; if the Worker
> can't be reached the text passes on the on-device check alone). Used
> for: Edit-profile name, Sky Note (sheet stays open with the reason),
> caption + text stickers on the video (before any upload; Post button
> spinner), comments/replies (**now BEFORE the write** - send button
> spinner; the Render check still runs after), live comments, live
> title (Go Live dialog stays open). `main.dart`: the email-prefix first
> name falls back to "User" if `ContentFilter` refuses it.
> `content_filter.dart` rewritten (per-word English, Burmese boundary +
> allow list, the t.me/wa.me check never worked before; removed
> မိန်းမကလေး and ကျားကောင် - normal words). NOT checked: chat (private,
> Report only), story text, images/videos (steps 2-3, see To-do 01).
> **Worker changed -> deployed to BOTH Workers.** Tested in Node (~65
> cases). Prod APK built and installed the same evening. **Open bug:** Ko
> reports that `ခွေးကောင်` typed WITHOUT a space still posts as a Home
> comment (dev and prod), while `ခွေး ကောင်` is blocked - the same text
> typed into chat is blocked by both the Worker and ContentFilter in
> tests, so the phone's keyboard probably stores different characters
> (autocorrect / suggestion). Next step: Ko copies the posted comment
> (or the text from the input box) into chat to see its code points._
>
> _21 Oct 2026 (evening, confirmed by Ko on Fly Dev): **AI layer for
> `/moderate-text` - OpenAI omni-moderation, any language.** Text that
> passes the word lists goes to `https://api.openai.com/v1/moderations`
> (`omni-moderation-latest`, free; free accounts get roughly 10,000
> requests/day per forum reports). Blocks the flagged categories
> harassment(/threatening), hate(/threatening), sexual(/minors),
> violence/graphic, illicit/violent, and plain violence only at score
> >= 0.8; self-harm is NOT blocked. Skips texts with < 3 letters, caches
> answers 30 min (500 texts per Worker instance), 3.5 s timeout; no key /
> 429 / error / timeout -> the word lists' answer stands (logged
> `moderate-text: OpenAI ...`). App unchanged (still `reason: 'language'`).
> New Worker secret **`OPENAI_API_KEY`** on BOTH Workers - OpenAI key
> `fly-moderation` (Ko's OpenAI account, Default project,
> Restricted: only Moderations, no expiry, **no billing/card** - so it
> can never be charged). `/privacy` updated (Last updated 21 October
> 2026): OpenAI listed as a provider, automatic checks of posted text
> mentioned, chats not sent. Found on the OpenAI API keys page: an OLD
> key (created 21 Aug 2026, **revoked**, "last used" 21 Oct 2026) -
> probably the one fly-moderation on Render uses, which would mean
> Render's checks have been failing (fail-open) - see To-do 01.
> Tested on the phone: `I will find you and hurt you` is blocked, but
> the AI does NOT catch Burmese threats (`မင်းကို သတ်ပစ်မယ်` passed), so
> `MOD_MY_BLOCK` got threat phrases with "you" in front (မင်း/နင့်/နင်/
> ညည်း/မင်းတို့/နင်တို့ + ကိုသတ်, ...ကိုရိုက်သတ်, မင်း/နင် + သေပြီ/သေမယ်) -
> "ခြင်တွေကို သတ်ပစ်မယ်" (mosquitoes) and news "...သတ်ခံရ" still pass._
>
> _21 Oct 2026 (night, confirmed by Ko on Fly Dev, phones A and B):
> **Terms of Use + Community Guidelines + "I agree" (Google Play UGC
> policy).** New public Worker page **`GET /terms`** (alias
> `/terms-of-use`; `/community-guidelines` redirects to
> `/terms#community-guidelines`), `TERMS_PAGE_HTML` (`String.raw`, same
> look as /privacy, "Last updated: 22 October 2026 · Version 1"): who can
> use Fly (13+), your content + licence, Community Guidelines (12 "not
> allowed" groups: child safety, hate, harassment, violence, nudity,
> self-harm, illegal goods, scams/spam, impersonation, privacy,
> copyright, harmful false info), how Fly keeps it safe (automatic
> checks, reports/blocks, reporter never shown, actions, reason +
> appeal by email), copyright (`kCopyrightContactEmail`), coins/gifts
> (no cash value), ending accounts, legal part, contact. Written by
> Claude - **not checked by a lawyer** (do that before earning money).
> /privacy got the same Terms/Guidelines/Privacy tabs and a line about
> storing which Terms version was accepted ("Last updated: 22 October
> 2026"). App: NEW **`lib/screens/terms_consent.dart`** (`kTermsVersion
> = 1`, URLs always prod Worker, `openFlyWebPage`, `termsAcceptedFields()`
> = `termsVersion`, `termsAcceptedAt`, and **deletes `dateOfBirth`**,
> `TermsConsent.ensureAccepted(context)`, `TermsConsentScreen` "Before
> you fly 🕊️": glass card, 5 emoji rules, link chips, gradient "I
> agree", "I don't agree - log out", `PopScope(canPop: false)`).
> `signup_screen.dart`: unticked "I agree to the Terms of Use and
> Community Guidelines, and I've read the Privacy Policy" checkbox
> (links open the pages), required; it saves `termsAcceptedFields()`.
> **Bug fixed:** sign-up used to SAVE `dateOfBirth` on users/{uid}
> although the Privacy Policy says it is not saved (nothing read it) -
> no longer saved, and old values are deleted when the person taps I
> agree. `main_navigation_screen.dart`: `_maybeShowOnboardingOnce()`
> first awaits `TermsConsent.ensureAccepted` (once per account; offline
> -> skipped this run). No rules change (owners may write their own user
> doc). Worker changed -> deployed to BOTH Workers. Lesson again: the
> first dev build was STALE (string check False) - fixed with the full
> gradlew --stop / kill java / delete build / flutter clean recipe (§7
> step 5). **Prod rollout done the same night** (prod APK tested on A
and B: consent screen, text moderation, AI threat check, posting - all
OK). Play Console: Terms URL =
> `https://livekit-token-worker.chakaboycom.workers.dev/terms`._
>
> _22 Oct 2026 (after midnight, confirmed by Ko on Fly Dev): **pictures
> are checked BEFORE upload - sexual/nude, graphic violence, self-harm -
> and the Render server is gone.** Ko's priority: sexual videos/photos
> must not get in, so pictures **fail closed**. New Worker route
> **`POST /moderate-image {images: [base64 JPEG/PNG, max 16], kind}`**:
> each image is its own OpenAI omni-moderation request, 4 at a time,
> stops at the first refusal; blocks `sexual` flagged OR sexual score >=
> **`MOD_IMG_SEXUAL_SCORE` (0.4)** -> `nudity`, any self-harm flag ->
> `self_harm`, `violence/graphic` flagged or violence >= 0.85 ->
> `violence`; answers `{ok:false, reason}` or `{ok:true, checked}`
> (`checked:false` = no key / OpenAI error / timeout 9 s). App
> (`moderation_service.dart`): `checkVideo(file, startMs, endMs)` takes a
> JPEG frame (512 px, `video_thumbnail` - now a DIRECT dependency in
> pubspec, same 0.5.6 that video_trimmer_2 pulled in) every 2 s of the
> part being posted (min 6, max 16, 2%..98%); `checkImage(bytes)`
> shrinks big photos to 512 px PNG (dart:ui); `ModerationResult.retryable`
> + `.unchecked(kind)` = "We couldn't check your video/photo right now..."
> when the check can't run (fewer than half the frames readable, HTTP
> error, `checked:false`) -> upload refused. Wired into: feed posts
> (`post_upload_manager.dart`, before trim/compress/upload, pill "Checking
> video...", unchecked -> failed WITH Retry, refused -> no Retry), video
> and photo stories + the text on them (`story_screen.dart`,
> `_StoryRejected` shows the reason), profile photos (`profile_screen.dart`
> `_saveProfile`). Chat photos are NOT checked (Ko's choice: private
> between friends; Report). **fly-moderation (Render) is no longer called
> anywhere** (caption, video, comment re-check removed;
> `home_screen.dart` lost its now-unused `dart:convert` import) - its
> Render service can be shut down. Known gaps: a short scene between two
> frames, sound, and OpenAI images have no "minors" category; beach/gym
> photos may be refused (raise MOD_IMG_SEXUAL_SCORE if too strict).
> Tested on the phone: flower story OK, blood / nude-painting story and
> profile photo refused, normal 30 s video posted, Airplane mode ->
> "couldn't check". Worker changed -> deployed to BOTH Workers. **Build
> lesson (twice tonight):** a plain `flutter build` after replacing Dart
> files produced a STALE APK (new string False, old string True) - from
> now on use the full clean recipe (§7 step 5) whenever Dart files
> changed, and always do the new/old string pair check. **Prod rollout
> done 22-23 Oct 2026** (clean prod build, string pair check OK, tested
> by Ko on the phones)._
>
> _24-25 Oct 2026 (confirmed by Ko on Fly Dev, phones A and B): **"Who
> can watch" - post audiences, step A of 4** (like Facebook Public /
> Friends / Only me, TikTok Everyone / Friends / Only you). NEW
> **`lib/screens/post_audience.dart`**: `enum PostAudience` (`everyone`
> 🌍, `followers` 👥 "Followers & Friends" = people who follow the owner
> + the owner's friends, `friends` 🤝, `only_me` 🔒; stored as
> `posts/{id}.audience`, missing = everyone), `audienceOf(data)`,
> `canSeeAudience(data, myUid)` (instant, from FriendService +
> FollowingService), `showAudiencePicker` sheet, `AudiencePickerTile`
> (ValueNotifier, on the Post screen under the caption), `AudienceBadge`
> chip. NEW **`lib/following_service.dart`** (`FollowingService`, live
> users/{me}/following, started in MainNavigationScreen next to
> FriendService). `isVideoVisibleTo` now also checks the audience, so
> Home (For You + Following), Shorts, search results, notification posts
> and stories (no field -> everyone) hide what I may not see; also
> filtered: FullScreenVideoScreen, UserVideoFeedScreen + public profile
> grid (same filter so tapped indexes match), Saved; hashtag and sound
> pages show Everyone posts only. Only Everyone posts: share sound
> (checkbox hidden otherwise; `PostJob.shareSound` forced false),
> `SearchService.indexPost` (Worker `searchPostStatement` also DELETES a
> non-public post from D1 - `searchPostIsPublic`), share sheet / repost
> / external link (`_openShareSheet` reads the post's audience first:
> owner gets "🔒 Only me only - this video can't be shared...", others
> "This video isn't public..."). My own non-public videos show the chip
> top-left in the feed. Worker changed -> deployed to BOTH Workers. No
> rules change yet. **Limits of step A:** only the phone hides private
> posts - a modified app can still read them (step C), and Home still
> downloads every post (step B). Prod APK not built yet._
>
> _25 Oct 2026 (night, done by Ko on both projects): **"Who can watch"
> step B1 - every post has an `audience` now.** New Worker admin page
> **`GET /posts-audience-backfill?token=SEARCH_ADMIN_TOKEN`** (40 posts a
> page - the free plan allows 50 subrequests per request; a first
> 100-post version stopped half-way on prod and finished when reopened;
> only sets `audience: 'everyone'` where the field is missing, so it is
> safe to run again). Results: prod `aung-1756e` 55 posts (all set),
> dev `fly-dev-58b29` 16 posts. Also `/bunny-webhook` now adds
> `audience: 'everyone'` to a post that has none (posts from app builds
> older than step A) when its video is ready. `SEARCH_ADMIN_TOKEN` was
> replaced on both Workers that night (the old value could not be read
> back from Cloudflare); it is only used by the two backfill pages. Next:
> step B2 (queries)._
>
> _25 Oct 2026 (afternoon, confirmed by Ko on Fly Dev, phones A and B):
> **"Who can watch" step B2 - feeds no longer download every post.**
> Home For You = `where('audience', '==', 'everyone')` + `orderBy
> createdAt desc` + `limit(kHomeFeedLimit)` (100, const in
> home_screen.dart; reposts limited too). NEW
> **`lib/screens/circle_posts.dart`** (`CirclePostsFeed`, owned by
> HomeScreen): my own posts (`userId == me`, any audience) + non-public
> posts of friends / followed accounts (`userId in [10]` AND `audience in
> [followers, friends]`, rebuilt only when FriendService /
> FollowingService change; no orderBy -> no index); Home merges both
> (dedupe by id, `ValueListenableBuilder` on `_circle.docs`) and still
> filters with `isVideoVisibleTo`. Shorts (`videoType == short` +
> audience everyone + limit), FullScreenVideoScreen (same as For You; a
> tapped friends-only video falls back to the single-video view),
> hashtag page (+ audience + limit) and sound page (+ audience) ask for
> Everyone posts only. Profile grids / UserVideoFeedScreen still read
> `userId == X` (all of that person's posts, filtered on the phone) -
> step C must change them. **Composite indexes (posts, scope Collection)
> created in BOTH projects:** `audience Asc, createdAt Desc`;
> `videoType Asc, audience Asc, createdAt Desc`; `hashtags Arrays,
> audience Asc, createdAt Desc`. Lesson: a leading space in the
> Collection ID created an index on "%20posts" (useless - deleted) and a
> leading space in a field path is refused - type names without spaces.
> Known limit: Following shows followed people's Everyone posts only from
> the newest 100 overall (paging / per-account query later). No Worker /
> rules change. Prod APK not built yet - check all 3 prod indexes say
> Enabled first, or Home shows only a spinner._
>
> _25 Oct 2026 (evening, confirmed by Ko on Fly Dev, phones A and B, with
> the new rules published to **fly-dev-58b29 only**): **"Who can watch"
> step C - the server enforces it.** `firestore.rules`: new helpers
> `isFriendOf(owner)` (users/{owner}/friends/{me}), `isFollowerOf(owner)`
> (users/{owner}/followers/{me}), `canSeePost(data)` (audience
> everyone / owner / friends -> friend / followers -> friend or follower;
> missing field = everyone; friends checked first = one exists() for a
> friend), `canSeePostId(postId)`. posts: `read` only if canSeePost;
> create/owner-update must keep audience one of the 4 values; others may
> only change their own reaction AND must be allowed to see the post;
> comments + replies: read/create only if canSeePostId. (views / saves /
> shares subcollections unchanged - counts only.) **Rules are not
> filters**, so every app query on posts now proves itself: Home/Shorts/
> full screen/hashtag/sound = audience == everyone; my own = userId ==
> me; Search = documentId in [...] + audience == everyone
> (`_fetchInOrder(..., everyoneOnly: true)`); profile grid +
> UserVideoFeedScreen = **`postsOfUserQuery(owner)`** (post_audience
> .dart: userId == owner + audience whereIn
> `allowedAudienceIdsFor(owner, me)` - friend [everyone, followers,
> friends], follower [everyone, followers], else [everyone], mine = no
> filter); CirclePostsFeed = friends chunks (audience in [followers,
> friends]) and follow-only chunks (audience == followers), **4
> accounts per query** (rules allow 10 exists() calls per query), and it
> re-queries when my friends set changes too; Saved = one `get()` per
> post (a documentId-whereIn query would be refused as soon as one saved
> post turned private). **ROLLOUT ORDER (important):** rules must be
> published only AFTER every phone runs an APK with these queries - an
> older APK asks for all posts and its Home / profiles break
> (permission-denied). Prod is still on the OLD rules: next = check the 3
> prod indexes are Enabled -> prod APK -> install on A and B -> then
> publish the same firestore.rules to aung-1756e. Note: Bunny video URLs
> are still public to anyone who has the link (signed URLs later)._
>
> _25 Oct 2026 (night, confirmed by Ko on prod, phones A and B): **"Who
> can watch" A + B + C rolled out to prod.** Order followed: the 3 prod
> composite indexes Enabled -> clean prod APK (string checks OK) on A and
> B -> tested with the old rules -> **firestore.rules published to
> aung-1756e** -> tested again (Home, Shorts, profiles, a Friends video
> visible to the friend, an Only me video hidden, search, saved, chat,
> stories, notifications). Both projects now run the same rules. Any
> phone still on an older APK will see an empty Home / profiles until it
> updates. Next: step D (change who can watch after posting)._
>
> _25 Oct 2026 (late night, confirmed by Ko on dev AND prod - Worker only,
> no APK): **server-side video re-check (hack-proof moderation).** When
> Bunny's webhook says encoding FINISHED (status 3), the Worker
> (`modCheckBunnyVideo`) sends Bunny's own pictures of the video to
> OpenAI - the "seek" sprite sheets (`{guid}/seek/_0.jpg`, `_1.jpg`...,
> 6x6 grids, one frame every 2 s, ~72 s per sheet, max 8 sheets spread over
> long videos) + `thumbnail.jpg` - as https URLs (OpenAI downloads them; no
> base64 in the Worker). Same thresholds as `/moderate-image`. If refused:
> the post / story doc is DELETED, the Bunny video is deleted, the D1
> Search row is deleted, `videoStatus/{guid}` gets `blocked: true,
> blockReason`, and the case is logged in **`moderationActions/{guid}`**
> (kind, reason, userId, removed, createdAt; no rule = clients can't read
> or write it - for the future admin page). If the check can't run,
> nothing is removed (the phone already checked) and `videoStatus` gets
> `modChecked: false`. New plain Text variable on BOTH Workers:
> **`BUNNY_CDN_HOSTNAME`** (prod `vz-a6ab9346-730.b-cdn.net`, dev
> `vz-6cc91834-d0e.b-cdn.net`; without it the re-check is skipped). Test
> page: `GET /moderation-video-test?token=SEARCH_ADMIN_TOKEN&video=<Bunny
> video ID>` shows the scores and removes nothing; `&remove=1` runs the
> REAL removal on that video (tested on dev with a harmless video: gone
> from the app and Bunny; never use it on prod user videos). Prod test: a
> normal video passed (sexual 0%, violence 64% / 52% - under 85%). Known
> gaps: the video is visible for a few seconds between "playable" (status
> 4) and the check (status 3); sprite cells are small (300 px), so the
> phone check stays the main one; the owner gets no notification yet
> (comes with the Report system); a post created AFTER a refusal (hacked
> app) keeps pointing at a deleted video; sound is not checked._
>
> _25 Oct 2026 (late night, confirmed by Ko on dev AND prod with phones A
> and B - Worker only, no APK, no new variable): **the two Worker security
> holes are closed.** (1) `POST /token` (`handleTokenRequest(body, env,
> caller)`): the LiveKit identity is now ALWAYS the caller's verified
> uid (`participant_name` only becomes the display `name` claim); room
> `live_{host}` -> the host may publish, everyone else gets a watch-only
> token (canPublish / canPublishData false); a call room `{uidA}_{uidB}`
> (sorted, `pairOtherId()`) -> only one of those two, and only while
> `users/{me}/friends/{other}` exists; any other room name -> 403. Side
> fix: live viewers used their email prefix as identity (leaked emails,
> and two viewers with the same prefix kicked each other out). (2)
> `POST /call-push` (incoming_call / call_cancelled / chat_message): the
> room / chatId must be a pair that includes the caller, the two must be
> friends (cancel is allowed after an unfriend so ringing can always be
> stopped), and `fcmToken` must equal the OTHER person's
> `users/{other}.fcmToken`; on a call the callerId / name / photo come
> from the caller's own users doc (body callerId ignored). Tested: video +
> voice call, cancel before answer, chat push with Fly swiped away, Live
> host + viewer._
>
> _26 Oct 2026 (1 am, confirmed by Ko on DEV only - prod NOT done yet):
> **Report system step 1.** New `lib/screens/report_sheet.dart`
> (`showReportSheet(context, type: ReportTargetType.post|comment|user,
> targetId / targetPath)`, reasons sexual / child_safety / hate /
> violence / self_harm / spam / other, "Your report is anonymous") used
> by the video ⋮ menu (home_video_post.dart), the comment long-press menu
> (home_comments.dart, sends `ref.path` so replies work) and the profile
> menu (public_profile_screen.dart); the three old sheets that wrote
> `reports` directly are gone. Worker `POST /report` (`handleReport`):
> one report per person per target (`reports/{key}~{uid}`, key =
> `type~path`), never your own content; AI asked once per target
> (`reportAiFlags`: post caption + `modCheckBunnyVideo`, comment text),
> state in `reportTargets/{key}`. **Rules (Ko, 26 Oct - against groups
> ganging up on a good video; like Facebook/TikTok "the number of
> reports never decides"):** (1) first counted report -> AI with normal
> thresholds, agrees -> hide; (2) 3 different people with the SAME reason
> -> AI again, stricter, for that reason only (`REPORT_STRICT`, e.g.
> sexual >= 25%, child_safety sexual >= 15% / sexual-minors >= 10%,
> violence >= 60%, hate >= 30%; any OpenAI flag counts) -> agrees -> hide;
> (3) still fine -> NOT hidden: a public post gets **limited reach**
> (`audience: 'followers'` + `audienceBeforeLimit` + `limitedByReports` +
> `limitedAt`: leaves For You / Search / strangers, followers + friends
> still see it) and `reportTargets.needsReview: true` for Ko; (4)
> child_safety / self_harm -> needsReview + priority high from the first
> report; (5) reporters whose `users.termsAcceptedAt` is < 24 h old are
> stored with `counted: false` and ignored. Test overrides (plain Text
> variables, fly-dev-worker only): `REPORT_RECHECK_AT` (default 3),
> `REPORT_MIN_ACCOUNT_AGE_HOURS` (default 24). Users are only recorded,
> never hidden. Hide = post `audience: 'only_me'` +
> `audienceBeforeHide` + `hiddenByReports` + `hiddenReason` + `hiddenAt`
> (so every feed / query / rule hides it; owner still sees it) and the D1
> row is deleted; comment / reply `hidden: true` + `hiddenByReports`.
> Logged in `moderationActions/report~{key}` (priority high for
> child_safety / self_harm). firestore.rules: `reportFields()` (incl. the
> limit fields); nobody but the Worker may set them; the owner can't
> change the audience of a hidden or limited post; the post owner can't
> unhide a comment hidden by reports;
> client-written `reports` may not carry `targetKey` (only Worker reports
> count). Tested on dev with the first version (count-based: 2 Child
> safety reports hid it): the video vanished for the reporters, the owner
> still sees it - but as "🔒 Only me" (confusing). The anti-brigading
> rules above replaced that version the same night (Worker + rules only)
> and were **confirmed on dev on 27 Oct** (with REPORT_RECHECK_AT=2 /
> REPORT_MIN_ACCOUNT_AGE_HOURS=0 on fly-dev-worker): B and C (not a
> follower) both reported Spam -> the AI still said fine -> the post got
> `limitedByReports: true`, `audience: followers`, `needsReview: true`;
> it vanished for C, the owner still sees it. Planned (agreed with Ko 27
> Oct): Restore by Ko marks the post "reviewed" so the same brigading
> can't limit it again (only the AI can then), and reporters whose
> reports Ko rejects 3 times stop being counted. **Next = step 2:** "Under
> review" for the owner instead of Only me + a notification with the
> reason + Appeal; then step 3 admin page (remove / restore -> restore
> puts audienceBeforeHide back). Roll steps 1+2 to prod together._
>
> _27 Oct 2026 (confirmed by Ko on DEV only - prod NOT done yet):
> **Report system step 2.** New `lib/screens/report_review.dart`:
> `isUnderReview(post)` (hiddenByReports or limitedByReports),
> `ReviewBadge` (orange tappable "Under review" chip shown on MY video in
> home_video_post.dart instead of the Only me / Followers chip),
> `showReviewSheet(context, postId)` (live post doc: hidden -> "Your video
> is hidden", limited -> "Your video is only shown to your followers",
> "Reported for: <reason>" from hiddenReason / limitedReason - never who,
> Community Guidelines link, one Appeal with an optional 300-char
> message -> "✅ Appeal sent" once appealStatus is set), and
> `ReportedCover` (blurred "Thanks for reporting - You won't see this
> video again" + Next video, over a video I reported; the player stays
> paused - `_reportedByMe` guards autoplay / loop replay). `ReportedPosts`
> (report_sheet.dart): the posts I reported, **per account**
> (SharedPreferences `reported_posts_v2_{uid}`, reloads on auth change -
> v1 was per phone and a 2nd account on the same phone saw the cover too,
> fixed the same night). Worker: on a post hide / limit it writes
> `users/{owner}/notifications/mod~{key}~{action}` (type `moderation`,
> fromId `fly`, fromName `Fly`, postId, action, reason, text); a limit now
> also stores `limitedReason`; new `POST /appeal {postId, message}`
> (`handleAppeal`: owner only, post must be hidden or limited, one per
> post -> post `appealStatus: 'pending'` + `appealedAt`,
> `reportTargets/{key}` appealed / appealMessage / needsReview /
> priority high, logged in moderationActions). notifications_screen.dart:
> type `moderation` ("Fly - <text>", orange shield) opens
> showReviewSheet. firestore.rules: `reportFields()` now also has
> limitedReason, appealStatus, appealedAt. Tested on dev (A + B + C):
> notification arrived, sheet said "Reported for: Spam or scam", Appeal
> -> "Appeal sent"; the reporter's cover. Known: the chip sits at
> padding.top + 60, which overlaps the Stories bar on Home (the old
> Only me chip did too) - move it later. **Next = step 3:** admin page on
> the Worker (ADMIN token): the review queue from reportTargets
> (needsReview, appeals and priority high first) with Restore (puts
> audienceBeforeHide / audienceBeforeLimit back, clears the report fields,
> marks the post reviewed so the same brigading can't limit it again,
> notifies the owner) and Remove (delete + strike); reporters rejected 3
> times stop counting. Then prod: Worker + rules + APK together (do NOT
> copy the fly-dev-only REPORT_RECHECK_AT / REPORT_MIN_ACCOUNT_AGE_HOURS
> variables to prod)._
>
> _27 Oct 2026 (evening, confirmed by Ko on DEV only - prod NOT done yet;
> Worker only, no APK, no rules change): **Report system step 3 - admin
> page.** Worker `GET /admin` = Ko's review page (Fly gradient, DEV / PROD
> pill from FIREBASE_PROJECT_ID). Ko types `SEARCH_ADMIN_TOKEN` on the page
> (never in the link; kept in that tab's sessionStorage, 🔒 forgets it);
> its calls go to `POST /admin-api` (header `X-Admin-Token`, actions
> `queue` / `restore` / `remove` with `key`), routed before the Firebase
> check. Strict CSP (connect-src 'self', frame-src only Bunny's
> iframe.mediadelivery.net player), everything people wrote is shown with
> textContent, reporter ids never reach the page. Queue = `reportTargets`
> with `needsReview: true` (posts + comments; user reports are still only
> recorded), appeals first, then priority high, then newest; each card:
> thumbnail (tap = Bunny embed player), owner + strikes, caption /
> comment, "Owner says" appeal text, reason bars, AI result, filter chips.
> **Restore** (called "Keep up" when nothing was hidden / limited): post
> audience back from audienceBeforeHide / audienceBeforeLimit, ALL report
> fields deleted (REPORT_POST_FIELDS incl. appealStatus), back into D1
> Search if public; a comment hidden BY REPORTS gets hidden: false (a hide
> by the video owner is left alone); `reportTargets.reviewedOk: true` (on
> reportTargets, NOT the post - the owner could set a post field) -> later
> report waves can't limit it again, only the AI's strict look can still
> hide it; its open reports -> status `rejected`, each reporter
> `reporterStanding/{uid}.rejected +1`; owner note `mod~{key}~restored`
> ("Good news! ...", postId so the sheet says "not under review").
> **Remove**: deletes the post (+ Bunny video, D1 row, `sounds/{postId}`
> -> status removed) or the comment / reply; `moderationStrikes/{owner}`
> strikes +1 (+ lastReason / lastTargetPath / lastStrikeAt); reports
> `accepted`, reporters accepted +1; owner note `mod~{key}~removed` with
> the reason and NO postId (the post is gone). An already-deleted target
> is just cleared ("Clear from queue", reports `dismissed`). **Ko's rule
> (27 Oct): strikes and reporter counts never go in `users/{uid}` (the
> user can edit their own doc) - only in `moderationStrikes` /
> `reporterStanding`, which have no rule = no app access.** handleReport
> changes: a reporter with 3 rejected reports is stored `counted: false`;
> a report Ko already decided (`REPORT_DECIDED` rejected / accepted /
> dismissed) is not reset by reporting again and no longer counts in
> reportCounts. Writes use one Firestore `:commit` (with `increment`
> transforms) and the queue one `:batchGet` - few subrequests (free plan
> = 50). Tested on dev: queue showed both test posts (appeal + high
> priority first), Bunny player plays, Restore -> "Good news" notification
> + "Your video is not under review", Under review chip gone; Remove ->
> video gone. Note: B and C couldn't re-report the restored video - it is
> covered for them by ReportedCover (they reported it, step 2), as
> designed. Known: removing a comment leaves its replies in Firestore
> (invisible in the app); strikes are only counted (no ban yet). **Next:**
> roll steps 1+2+3 to prod together (Worker + firestore.rules + APK; do
> NOT copy REPORT_RECHECK_AT / REPORT_MIN_ACCOUNT_AGE_HOURS to prod), then
> what strikes do (e.g. 3 -> no posting for a while)._
>
> _28-29 Oct 2026 (confirmed by Ko on PROD with two phones): **Report
> system steps 1 + 2 + 3 are live on prod.** Order used: prod Worker
> `livekit-token-worker` (same file as commit `b8c358b`; Ko confirmed no
> dashboard edits since `6083b08`) -> prod rules on `aung-1756e` (check:
> the Rules page contains `appealStatus`) -> prod APK `Fly-28Oct-report.apk`
> (built WITH `--build-number`, string check `Your video is not under
> review` = True). REPORT_RECHECK_AT / REPORT_MIN_ACCOUNT_AGE_HOURS were
> NOT added to prod (defaults 3 / 24 h apply). Prod `/admin`
> (`livekit-token-worker.chakaboycom.workers.dev/admin`, green PROD pill)
> showed "All clear", then a Child safety report from a second account ->
> one card HIGH PRIORITY + VISIBLE (post not hidden), Keep up -> All clear.
> Lessons: (1) the first prod APK was built WITHOUT `--build-number`
> (versionCode 1 = lower than the installed app) and the phone said
> "package appears to be invalid" / "problem while parsing the package" -
> the assistant first blamed the Drive copy; always use the build command
> in §7 step 5. (2) "Could not send the report" when Ko reported from the
> post owner's own account - the Worker correctly answered 400 `own
> content`, but the app still offers "Report post" on my own post and
> shows one generic error (To-do). (3) On prod the card said "AI: not
> checked yet" (reportAiFlags returned null: OpenAI timeout or a video
> picture that couldn't be checked) - the post is then not hidden and
> the next report retries; look at the Worker logs (To-do)._
>
> _29 Oct 2026 (confirmed by Ko on DEV only - prod NOT done yet): **Report
> errors say what happened.** `report_sheet.dart`: `sendReport` now returns
> `ReportResult` (sent / ownContent / gone / failed) instead of a bool -
> Worker 400 `own content` -> "You can't report your own video." (comment /
> account likewise), `{ok, gone}` -> "This video was already removed.
> Thanks!", anything else / no network -> "Could not send the report.
> Check your connection and try again."; the "You won't see this video
> again" cover only after `sent`. No Worker / rules change. Tested on dev:
> own video, someone else's video, airplane mode. **APK lesson (Ko asked
> for it to be written down so it never happens again):** the first build
> (362 s, string check NEW = True) still showed the OLD text on the phone -
> a second check found NEW = True AND OLD = True in the same libapp.so
> (stale build cache), and the phone had also installed an old
> `app-dev-release.apk` from Drive. Fixed by the full clean (5a) -> NEW
> True / OLD False. §7 step 5 is now a fixed APK recipe (5a-5e): always
> clean, build + copy in one line, always a True/False pair, send only the
> uniquely named file. **Next:** hide "Report post" on my own video
> (home_video_post.dart ••• sheet: A = "Under review - see why" + "Delete
> video", or B = no ••• on my own video - Ko to choose), then prod APK._
>
> _29 Oct 2026 (late, confirmed by Ko on DEV only - prod NOT done yet):
> **no ••• on my own video.** `home_video_post.dart`: new getter
> `_isMyPost` (signed-in uid == widget.userId); the ••• button under the
> right-side rail AND the one in the repost row are only built when
> `!_isMyPost`, so "Report post" can't appear on my own video; inside
> `_showReportBlockSheet` "Report post" also got `if (!isOwnPost)` as a
> safety net (Reply with video / Block were already guarded). Ko chose
> plan A in steps, one at a time: step 1 = hide ••• (this); step 2 (next)
> = bring ••• back on MY video with "Under review - see why" (only when
> isUnderReview) + "Delete video" (confirm dialog, like profile_screen.dart
> `_confirmDelete`). Built with the full APK recipe (5a clean, 5b
> `FlyDev-bn10292238.apk`, 5c pair: this change adds/removes no text, so
> the 29 Oct report strings were used - NEW True / OLD False - to prove the
> build isn't stale). Tested: no ••• on my video, ••• + Report / Reply /
> Block on someone else's. No Worker / rules change._
>
> _29 Oct 2026 (night, confirmed by Ko on DEV only - prod NOT done yet):
> **plan A step 2 - my own video's ••• menu.** `home_video_post.dart`: the
> ••• button is back on every video (side rail + repost row); on MY video
> it opens `_showMyPostSheet(context, livePostData)` instead of
> `_showReportBlockSheet`: "🛡️ Under review - see why" (only when
> `isUnderReview(post)`, opens `showReviewSheet`) and "🗑️ Delete video"
> (`_confirmDeleteMyPost`: same "Delete video?" dialog and
> `posts/{id}.delete()` as Profile's `_confirmDelete`; every feed listens
> to its query, so the video just leaves the list; snackbar "Video
> deleted"). Report post never shows on my own video. Like Profile's
> delete, the Bunny file and the D1 Search row are NOT removed (known
> gap, same as before). APK recipe: `FlyDev-bn10292326.apk`, 5c NEW `What
> happened, and how to appeal` True / OLD `Could not send the report.
> Please try again.` False. Tested: my video ••• = Delete video only,
> someone else's = Report / Reply / Block, Delete with Cancel and with
> Delete ("Video deleted", gone). 30 Oct (00:20) also tested the Under
> review row on dev: B + C reported a new test video of A as Spam -> A got
> the "only shown to your followers" note, ••• showed "Under review - see
> why" + "Delete video", the row opened the review sheet (Reported for:
> Spam or scam + Appeal), Restore in dev /admin -> ••• back to Delete
> video only. No Worker / rules change. **Next:** ONE prod APK for all
> three 29 Oct changes (report errors, no Report on my video, my video's
> ••• menu) - APK recipe 5a-5e with `--flavor prod`._
>
> _30 Oct 2026 (confirmed by Ko on DEV only - prod NOT done yet): **videos
> I reported leave the big feeds.** Before, a reported video only got the
> "Thanks for reporting" cover and stayed in the feed for good (after an
> app restart it sat at the top of For You as a big cover). Now
> `ReportedPosts` (report_sheet.dart) has a `loaded` ValueNotifier that
> fires when an account's list has been read from the phone (app start /
> sign-in / account switch - NOT when I report). Home (`home_screen.dart`)
> and Shorts (`home_feeds.dart` `_ShortsScreenState`) keep a COPY
> `_hiddenReported` of `ReportedPosts.ids` and drop those postIds (posts
> and reposts of them - a repost's postId is its originalPostId) right
> after the block filter. The copy is refreshed only when the feed starts
> over: `loaded` fires, For You <-> Following, Back-to-top
> (`_onScrollToTopSignal`), or Shorts opens - never at the moment of
> reporting, so the feed doesn't jump under my finger; until then the
> cover shows (TikTok-like). Profile / saved / notification / single
> video screens still show the cover instead (I opened them on purpose).
> Kept only on this phone (SharedPreferences, per account) - a reinstall
> forgets it. APK recipe: `FlyDev-bn10300054.apk`, 5c pair from the last
> text change (NEW `What happened, and how to appeal` True / OLD `Could
> not send the report. Please try again.` False). Tested on phone B:
> report -> cover, no jump; Following -> For You = gone; app restart =
> gone; Shorts = gone; A's profile = cover. No Worker / rules change.
> **Next:** ONE prod APK for all of 29-30 Oct (report errors, my video's
> ••• menu, reported videos leave the feeds)._
>
> _30 Oct 2026 (evening, confirmed by Ko on PROD with phones A and B):
> **the 29-30 Oct app changes are live on prod** - clear report errors, no
> Report on my own video, my video's ••• menu (Under review / Delete
> video), reported videos leave Home / Shorts. APK only (no Worker / rules
> change): full APK recipe with `--flavor prod` -> `Fly-bn10302018.apk`
> (348 s, `assembleProdRelease`), 5c NEW `What happened, and how to
> appeal` True / OLD `Could not send the report. Please try again.`
> False; installed as an update on both phones (no uninstall). Tested on
> prod: A's own video ••• = Delete video only (not pressed); B reported
> A's video "Something else" -> "Thanks for reporting" + cover; Following
> -> For You = gone; airplane mode -> "Check your connection". The APK
> recipe worked first time on all four builds of 29-30 Oct. Ignore the
> "A new version of Flutter is available" box - don't `flutter upgrade`
> in the middle of a release._
>
> _30-31 Oct 2026 (confirmed by Ko on DEV only - prod NOT done yet):
> **strikes do something now (TikTok / YouTube style, Ko: "like them but
> neater").** Ladder: every Remove on /admin = one strike item that counts
> for **90 days**; active strikes 1 = warning, **2 = no new videos /
> stories for 7 days**, **3+ = 30 days**, **child_safety = 30 days on the
> first strike**; 3+ or child safety also marks the account "Check
> account" on /admin. An existing longer pause is never shortened.
> Watching, likes, comments, chat and calls keep working.
> **Step A (Worker + rules):** `adminDecide` Remove writes
> `moderationStrikes/{uid}/items/{key}` {kind, reason, targetPath, severe,
> createdAt, expiresAt} and the summary `moderationStrikes/{uid}`
> {strikes (active count at that moment), postBanUntil, lastBanDays,
> lastReason, lastTargetPath, lastStrikeAt, needsAccountReview} in the
> same commit (`activeStrikeCount` lists items, `strikeOutcome` builds the
> ladder + the notification text with the exact end date, e.g. "...2nd
> strike, so you can't post videos or stories until 6 Nov 2026...").
> `/upload-video` answers 403 `{error: 'posting_banned', until}` while
> postBanUntil is in the future (`postingBanUntilMs`); firestore.rules
> `postingBanned()` (get moderationStrikes/{me}.postBanUntil >
> request.time) on posts AND stories create; `moderationStrikes/{uid}`
> + `items` = owner READ only, no writes (Ko: never in users/{uid});
> `reporterStanding` still has no rule (not even read). /admin shows "🚫
> no posting until ...", the "Check account" badge, and Remove's confirm
> sheet says what the strike will do (`removeOutcome`, from the queue's
> new `mainReason` / `postBanUntil` / `checkAccount`). Old dev strike
> docs from before (count only, no items) are simply recounted from the
> items from now on. **Step B (app):** new `lib/screens/posting_ban.dart`
> - `PostingBanGate` wraps UploadScreen (`build` -> `_buildUpload`): while
> paused it shows a full "Posting is paused" panel instead of the camera
> (Fly-gradient shield, "6 days 22 hours left" countdown, "You can post
> videos and stories again on Fri, 6 Nov · 11:17 PM" in phone time, Why =
> last reason, a 3-step gradient strike meter "2 in the last 90 days",
> "You can still" card, Community Guidelines link); it listens live to
> the summary + items and re-checks every 30 s, so it lifts by itself.
> `ensureCanPost()` (Create story, `addStory` in story_screen.dart) shows
> the same as a sheet before any picking. Fallbacks: `VideoUploadException`
> got `isPostingBan` (Worker 403) and post_upload_manager.dart /
> story_screen.dart turn a Firestore `permission-denied` into
> `postingBanShortText` when a pause is the reason (no more raw
> "[cloud_firestore/permission-denied]"). Lesson: Dart has no `catch (e)
> when (...)` - one such line made the whole file fail to analyze; use an
> `if` inside `catch`. APK recipe: `FlyDev-bn10310010.apk` (379 s), 5c NEW
> `Watch videos, like, comment, chat and call your friends.` True / OLD
> `Could not send the report. Please try again.` False. Tested on dev: 2
> Removes on A's test videos -> warning, then 7 days; A's story refused
> by the rules (step A, before B: raw error); after B the Upload tab shows
> the panel exactly as designed; deleting postBanUntil in the Console ->
> the camera came back by itself and a video posted. **Next:** prod
> (Worker -> rules -> APK), then step C = an "Account status" screen
> (Profile -> settings) with the strike list and when each one expires._
>
> _31 Oct - 1 Nov 2026 (confirmed by Ko on PROD): **strikes (steps A + B)
> are live on prod.** First proved prod was untouched since the last
> deploy: pasted the live prod Worker -> `git diff --ignore-cr-at-eol
> --stat b8c358b` = empty, live prod rules -> `git diff ... f2ef4aa` =
> empty, then `git checkout --` both files back to `41d9f74` and checked
> `function strikeOutcome` / `function postingBanned` = True before
> pasting. Order: prod Worker `livekit-token-worker` -> prod rules
> `aung-1756e` -> normal users could still post a video AND a story (the
> new `postingBanned()` rule does not block anyone without a pause) ->
> prod APK `Fly-bn10312340.apk` (APK recipe; 5a needed the "wait and
> retry" because `Test-Path build` was still True right after killing
> Java; 291 s `assembleProdRelease`) installed as an update on both
> phones: Upload and Create story open normally. The "Posting is paused"
> screen itself was NOT tried on prod on purpose (no real account gets a
> strike for a test) - it was tested on dev. **Next:** step C "Account
> status" screen, then the Under review chip, then "AI: not checked yet",
> then the launch list (Child Safety page, force-update, delete-account
> Bunny files, Play Console, closed testing with 12 testers for 14 days)._
>
> _1 Nov 2026 (confirmed by Ko on DEV only - prod APK NOT done yet):
> **strikes step C - "Account status" screen.** New
> `lib/screens/account_status_screen.dart`, opened from Settings (new
> first row "Account status - Strikes and posting limits",
> settings_screen.dart) and from "See account status" on the Posting is
> paused panel (posting_ban.dart). It listens (built once, Fly stream
> rule) to MY `moderationStrikes/{me}` + `items` (owner read only) and
> shows: a status hero card - 🟢 🐦 "Your account is in good standing" /
> 🟠 ⚠️ "Your account has a warning" (+ what the next strike would do) /
> 🔴 ⏸️ "Posting is paused" with the gradient countdown; the 3-step
> gradient strike meter "N of 3 strikes in the last 90 days"; "Strikes
> that still count" cards (reason, "Video/Comment removed · 30 Oct 2026",
> "89 days left" badge, a bar of how much of the 90 days is left, "Goes
> away on 28 Jan 2027", red line for child safety); "Past strikes (n)"
> (expired, greyed, tap to open); "How strikes work" (a person checks
> first - reports alone never remove anything, 1 = warning, 2 = 7 days, 3
> = 30 days, child safety = 30 days at once, strikes go away after 90
> days) + Community Guidelines. A failed read NEVER shows "good
> standing": `_LoadFailed` (📡 "Couldn't load your account status" + Try
> again, which restarts the listeners); the items stream uses
> `includeMetadataChanges: true` and ignores an empty cache-only first
> snapshot, plus a 12 s timeout, so offline + nothing cached = the error
> card (offline WITH a cache shows the last known status, like Facebook).
> No Worker / rules change. APK recipe: `FlyDev-bn11011740.apk`, 5c NEW
> `Couldn't load your account status` True / OLD `Could not send the
> report. Please try again.` False. Tested on dev: phone B (no strikes)
> = good standing; phone A = warning, 2 strike cards, 89 days left, goes
> away 28 Jan 2027; phone B in airplane mode after a restart = the
> Couldn't load card. **Live on prod 1 Nov 2026** (app only, no Worker /
> rules change): APK recipe `--flavor prod` -> `Fly-bn11011809.apk` (224
> s, 5c NEW `Couldn't load your account status` True / OLD `Could not send
> the report. Please try again.` False), installed as an update; prod
> Account status = 🟢 good standing, posting / stories work as before.
> **Next:** the Under review chip, then "AI: not checked yet", then the
> launch list._
>
> _1 Nov 2026 (evening, confirmed by Ko on DEV only - prod APK NOT done
> yet): **no chips on my own video - it all lives in the ••• sheet (Ko's
> idea).** First checked the old "Under review chip overlaps the Stories
> bar" note against real screenshots: it was WRONG - on Home the video
> item sits BELOW the Stories bar (a Column, not a Stack), and in full
> screen the chip sits under the back arrow; nothing overlapped. Ko then
> asked to drop the chips anyway for a cleaner video:
> `home_video_post.dart` no longer shows `ReviewBadge` / `AudienceBadge`
> on the video (the classes stay in report_review.dart /
> post_audience.dart, unused). `_showMyPostSheet` (my video's •••) =
> "Under review - see why" (when isUnderReview) + "Delete video" + a
> divider + "Who can watch: <label>" with the audience's icon and
> description (only for a non-Everyone post that is NOT under review -
> while under review the Worker changed the audience, so the review row
> explains it). New `_moreIcon(post, size, blur)` for both ••• buttons
> (side rail + repost row): on MY video that is under review it carries a
> small glowing orange dot, so the owner still notices without the chip.
> Tapping "Who can watch" does nothing yet (changing it = "Who can watch
> D", after launch). APK recipe: `FlyDev-bn11011858.apk`, 5c NEW `Who can
> watch: ` True / OLD `Could not send the report. Please try again.`
> False. Tested on dev: Friends test video on Home - no chip, ••• shows
> Delete video + "Who can watch: Friends / Only your friends". **Live on
> prod 1 Nov 2026** (app only): `Fly-bn11011915.apk` (224 s, 5c NEW `Who
> can watch: ` True / OLD False), installed as an update; a prod Friends
> video shows no chip and its ••• = Delete video + "Who can watch:
> Friends". **Next:** "AI: not checked yet" (Worker logs), then the launch
> list._
>
> _1 Nov 2026 (night, confirmed by Ko on DEV and PROD - Worker only, no
> APK, no rules): **"AI: not checked yet" solved - OpenAI image check now
> retries once.** Diagnosis: the prod report target
> `post~posts~YruhN5dtWjKxxRNRNIGc` (29 Oct, child_safety, Keep up) had
> `reports: 1` = the report WAS counted, so `reportAiFlags` did run - but
> got null (no answer). Re-running the same video
> (`ee3e5358-9d44-4f71-9a16-190390031634`) on the prod
> `/moderation-video-test` page (no remove) passed: seek/_0.jpg +
> thumbnail both answered (sexual 0 %, violence 1-2 %). So Bunny's
> pictures exist and the key works; on 29 Oct one picture simply got no
> answer just then (OpenAI busy 429 / slow / network) - Cloudflare logs
> from that day were already gone. Fix in
> `cloudflare/livekit_token_worker.js`: `modImageResult` now calls the
> new `modImageTry(imageUrl, env, timeoutMs)` and, when the try was a
> 429, a 5xx, a timeout or a network error (or an empty answer), waits
> `MOD_IMG_RETRY_WAIT_MS` (1.2 s) and tries ONCE more with
> `MOD_IMG_RETRY_TIMEOUT_MS` (6 s). A 4xx like 400 (picture not
> downloadable) is NOT retried. Logs `moderate-image: answered on retry`
> when the second try helped. Covers every image check (report, Bunny
> webhook re-check, phone photos). Worst case for a report ~20 s, under
> the app's 30 s report timeout. Mock-tested (200 / 429->200 / 500->200
> / error->200 / 400 = 1 call / 429->429 = 2 calls). Deployed to
> fly-dev-worker (test page on dev video `b2011226-...` = Passes, project
> fly-dev-58b29) and livekit-token-worker (prod video `ee3e5358-...` =
> Passes, project aung-1756e). Note: dev posts from before 6 Oct live in
> the PROD Bunny library, so the dev test page says "Bunny did not
> return this video" for them - pick a post made after 9 Oct. A report
> whose AI check still gets no answer stays `aiChecked` unset, so the
> next report tries again. **Next:** the launch list - Child Safety
> (CSAE) page first._
>
> _1 Nov 2026 (night, confirmed by Ko on DEV and PROD - Worker only, no
> APK): **Child Safety Standards page, step A of 3.** Google Play's Child
> Safety Standards policy (every Social app, age gate or not) needs: a
> public page against CSAE that names the app, in-app reporting, action
> on CSAM, following child-safety law, and a named point of contact.
> Ko's choices: contact = **chakaboycom@gmail.com** (same as Terms /
> Privacy; Ko's own name goes in Play Console as the person), child-
> safety removals = **permanent ban** (step B, not built yet), confirmed
> CSAM is **reported to NCMEC CyberTipline + Royal Malaysia Police** (Ko
> fills the form himself). New `CHILD_SAFETY_PAGE_HTML` served at
> `GET /child-safety` (also `/csae`, `/child-safety-standards`), same
> look as Terms: zero tolerance card, 1 What is never allowed (CSAM incl.
> drawn / AI-made, sexualising minors, grooming, sextortion, trading,
> trafficking; 13+ only), 2 How to report in the app (video ••• /
> comment long-press / profile ⋮ -> Report -> "Child safety (involves a
> minor)", email; urgent box: Malaysia 999, Talian Kasih 15999, NCMEC
> report.cybertip.org), 3 What Fly does (AI checks before posting +
> server re-check, child-safety reports urgent at the top of the queue,
> removal, permanent ban, reporting to NCMEC / PDRM, law-enforcement
> requests), 4 Following the law (Malaysia Sexual Offences against
> Children Act 2017), 5 Child safety contact. Terms + Privacy tabs got a
> 4th tab "Child Safety" (tabs now wrap); the Terms "Child safety"
> bullet now says "permanently ban the account and report it to the
> authorities. See our Child Safety Standards" (Terms version NOT
> bumped - nobody has to agree again). Only write on this page what Fly
> really does. **Play Console link (after step B):**
> `https://livekit-token-worker.chakaboycom.workers.dev/child-safety`.
> **Next:** step B = a child-safety Remove gives a PERMANENT ban (Worker
> + rules + app "account closed"), step C = Settings row "Child safety"
> (with B's APK)._
>
> _1-2 Nov 2026 (confirmed by Ko on DEV; PROD = Worker + APK
> `Fly-bn11020115.apk`, Settings row seen on the phone): **Child Safety
> steps B + C - a child-safety removal closes the account FOR GOOD.**
> Ko let the assistant choose: close everything (TikTok style) + a
> safety tick. **Worker** (`cloudflare/livekit_token_worker.js`):
> the admin Remove sheet now has **"Why is it removed?"** (a select,
> default = the reports' main reason - reporters can be wrong or abuse
> "Child safety"); picking Child safety shows a red tick box "I checked
> it myself: this really involves a minor (under 18)" and the button
> "⛔ Remove + close account" stays off until it is ticked. The API
> (`/admin-api` remove) takes `reason` + `minorConfirmed`; an unknown
> reason falls back to the main reason; child safety without the tick =
> 400 `confirm_minor` (old pages can't ban by accident). Child safety
> removal: strike item + summary `accountBanned: true`, `bannedAt`,
> `bannedReason`, `bannedTargetPath`, `postBanUntil` = 31 Dec 9999
> (`BAN_FOREVER_MS`), `needsAccountReview`; notification "your Fly
> account has been permanently closed..."; then
> `closeAccountForGood()`: (1) Identity Toolkit `accounts:update`
> {disableUser, validSince} with scopes identitytoolkit + cloud-platform
> (the Firebase service account may do this - worked on dev: the phone
> was signed out within the hour, sign-in refused), (2) every other
> post of theirs hidden like a report-hide (audience only_me,
> hiddenByReports + **hiddenByBan**, audienceBeforeHide kept; an already
> hidden one only gets hiddenByBan), (3) their stories deleted, (4) D1
> Search rows (users + posts) deleted, (5) `users/{uid}.accountClosed`.
> Each part on its own (one failing doesn't stop the rest); the toast
> says "⛔ Removed · account closed for good · N other videos hidden" or
> warns "login could NOT be turned off - see the Worker log". Queue rows
> of a banned owner say "⛔ account closed for good". Ko picking another
> reason (e.g. Nudity) on a child-safety report = the normal strike
> ladder, no ban. No firestore.rules change (postingBanned() already
> refuses posts / stories via postBanUntil; hiddenByReports already
> locks the audience). Local test with a fake Firestore: 18 checks +
> the old admin test all pass. **Undo a wrong ban by hand:** Firebase
> Console -> Authentication -> the user -> Enable; moderationStrikes/
> {uid}: delete accountBanned + postBanUntil; users/{uid}: delete
> accountClosed; each post with hiddenByBan: audience =
> audienceBeforeHide, delete hiddenByReports / hiddenByBan / hiddenReason
> / audienceBeforeHide. **App:** new `lib/screens/account_closed.dart` -
> `AccountClosedGate` (main.dart wraps MainNavigationScreen with it,
> key = uid) listens to my moderationStrikes doc and, when
> accountBanned, pops every route to the first and shows
> `AccountClosedScreen` (red ⛔, "This account has been closed",
> why, "Think this is a mistake?" + chakaboycom@gmail.com tap-to-copy,
> "Read the Child Safety Standards", "Sign out"; Back can't leave);
> login_screen.dart: `user-disabled` -> "This account has been closed."
> + `showAccountClosedDialog`; public_profile_screen.dart: someone
> else's profile with accountClosed -> "This account was closed";
> posting_ban.dart: a year-9999 ban says "Posting is turned off because
> this account was closed."; settings_screen.dart: new **Child safety**
> row ("Our standards and how to report", opens `kChildSafetyUrl` =
> `/child-safety`, terms_consent.dart). APK recipe: dev
> `FlyDev-bn11020013.apk` (366 s), prod `Fly-bn11020115.apk` (294 s), 5c
> NEW `Email us and a person from the Fly team will look at it:` True /
> OLD `Could not send the report. Please try again.` False. Dev test with
> a fresh test account C: banned while the app was open -> the closed
> screen appeared by itself; Sign out -> sign in again -> the red sheet.
> (The first dev test account's password was forgotten - it stays
> disabled.) Not tested: the closed profile view (A didn't follow C),
> and a ban on PROD (different service account - the first real prod
> child-safety removal must show the "closed for good" toast, NOT the
> "login could NOT be turned off" warning; if it warns, give that
> service account the Firebase Authentication Admin role). **Next:**
> force-update check, then delete-account Bunny files, then Play
> Console (Child Safety link:
> `https://livekit-token-worker.chakaboycom.workers.dev/child-safety`,
> point of contact = Ko + chakaboycom@gmail.com)._
>
> _2 Nov 2026 (confirmed by Ko on DEV and PROD): **force-update check +
> new build-number format.** Analysis found the old `MMddHHmm` build
> number would go DOWN on 1 Jan (Android / Play refuse a lower build) -
> now **`yyDDDHHmm`** (§7 5b: `$d = Get-Date; $bn =
> '{0:yy}{1:D3}{0:HHmm}' -f $d, $d.DayOfYear`), first builds
> `FlyDev-bn263062241.apk` (217 s) and `Fly-bn263062327.apk` (211 s),
> both installed as normal updates over the old `MMddHHmm` builds.
> **Worker:** `GET /app-version` -> `{minBuild, latestBuild, updateUrl}`
> from the plain-text Variables `MIN_APP_BUILD`, `LATEST_APP_BUILD`,
> `APP_UPDATE_URL` (optional, https only; missing / not a number = 0 =
> no check; `appVersionInfo()`), Cache-Control 60 s. **App:** new
> `lib/screens/app_update.dart` `AppUpdateGate` in `MaterialApp.builder`
> (main.dart, around the Navigator, so it covers every screen incl.
> login; DEV ribbon still wraps it): reads my build with
> `package_info_plus` (now a direct dependency in pubspec.yaml, 9.0.1),
> asks `<AppConfig.workerUrl>/app-version` on start + on resume (max
> every 5 min; every resume while blocked), 8 s timeout. build <
> minBuild -> full screen "Time to update Fly" + "Update now" + "Your
> version: x (build n)"; build < latestBuild -> sheet "A new version of
> Fly is ready" (Update / Later, once per app run). Update opens
> APP_UPDATE_URL, else `market://details?id=<package>`, else the Play
> web page. Offline / error / 0 = nothing (never lock people out by
> mistake). 5c NEW `A new version of Fly is ready` True / OLD `Could not
> send the report. Please try again.` False. Dev test on fly-dev-worker:
> no variables = nothing; LATEST 999999999 = sheet + Later; MIN
> 999999999 = full screen (build 263062241 shown); both deleted ->
> normal again on resume. Prod: Worker deployed, **no variables set**.
> **How to use it later:** after a Play release that old builds can't
> live with, set prod `MIN_APP_BUILD` to that release's build number;
> for a normal release set `LATEST_APP_BUILD` only. Builds before
> 263062241 have no check. **Next:** delete-account Bunny files, then
> Play Console._
>
> _3-4 Nov 2026 (confirmed by Ko on DEV and PROD): **Delete account now
> deletes my Bunny files + a deleted account looks deleted in chats.**
> **Worker:** `POST /delete-my-media {videoOffset}` (signed-in caller
> only, own uid): queries my `posts` + `stories` (userId) for their
> `bunnyVideoId`s -> deletes them from Bunny Stream; lists the Storage
> zone root (`sg.storage.bunnycdn.com/<zone>/`) and deletes every file
> named `<my uid>_...` (profile photos, story images, chat photos `<uid>_
> chat_...`, voice notes - /upload-image only accepts names starting with
> the caller's uid). Free-plan limit 50 subrequests/request ->
> `MEDIA_DELETE_PER_CALL = 40` per call (+ token, 2 queries, 1 list = max
> 44), returns `{done, videoOffset, deletedVideos, deletedFiles,
> videosLeft, filesLeft, storageOk}`; videos walk by offset, deleted files
> drop out of the next list. Mock test: 52 videos + 31 files in 3 calls,
> other users' and look-alike names (`meX_`) untouched, no caller = 401.
> Not covered: the public /delete-account web form (Ko deletes those by
> hand) and child-safety bans (closeAccountForGood keeps the files). If
> the zone root ever gets very big, move files into a folder per user.
> **App:** `profile_screen.dart` `_deleteMyBunnyMedia()` runs right after
> the password check and BEFORE the post / story docs are deleted, loops
> until done (max 25 rounds / 60 s, stops if a round deleted nothing,
> never blocks Delete account); dialog text now "This permanently deletes
> your account and everything you uploaded: videos, photos, stories, chat
> photos, voice messages, reposts and shared sounds." **Deleted account in
> chats (Ko's screenshot: the chat said "User" + "Add User as a friend to
> keep chatting"):** `chat_screen.dart` - the thread listens to
> users/{other}; no doc on the SERVER (a cache-only miss is ignored) or
> `accountClosed` -> header "Deleted account" / "Closed account" with a
> person_off icon (no photo), the message box / Add Friend banner is
> replaced by "This account was deleted - You can still read your old
> messages, but you can't reply.", no call buttons; the Messages list
> shows "Deleted account" (`kDeletedAccountDoc` marker in _ProfileCache,
> `isGoneAccount` / `goneAccountName`) and its avatar opens nothing; a chat
> photo whose file is gone shows "Photo not available" (errorBuilder).
> `public_profile_screen.dart`: no users doc -> "This account was deleted
> - The person deleted their Fly account." APKs: dev
> `FlyDev-bn263070024.apk` (Bunny part) + `FlyDev-bn263072213.apk` (341 s,
> chat part), prod `Fly-bn263072347.apk` (226 s); 5c NEW `This account was
> deleted` True / OLD `This will permanently delete your account, videos,`
> False. Dev test: the deleted user `ddSf6Q4P64hf02YgNobfSVDUtbX2` - Bunny
> Storage search = "No files found", the chat photo's b-cdn URL = 404
> (the CDN copy is gone too, no purge needed; the phone showed it from its
> own cache until the app restarted), chat shows "Deleted account" + the
> new banner. Prod: Worker deployed, APK installed (not tested with a
> real account on purpose). **Next:** Play Console setup, then closed
> testing (12 testers / 14 days)._
>
> _4 Nov 2026 (confirmed by Ko on DEV only - prod APK comes together with
> step 2 below): **Forgot password - clear result + "Open Gmail" opens
> the Gmail app.** Ko's report "the reset email doesn't reach Gmail any
> more": the code was fine - the address he tried
> (linlinaungnaing123qwa@gmail.com) only has an account in **Fly Dev**,
> but he asked from the **prod** app; with Firebase's email-enumeration
> protection a reset for an email with no account still answers "sent"
> and sends nothing. Also: Firebase's mails (noreply@<project>.
> firebaseapp.com) land in Gmail's Spam, and many tries in a row get
> paused (too-many-requests) or dropped by Gmail. New
> `lib/screens/password_reset.dart` `sendPasswordResetWithFeedback(context,
> email, {after})`, used by login_screen.dart (Forgot password) and
> profile_screen.dart (Delete account -> Forgot password?): spinner (max
> 20 s), then a dialog - sent = "Check your email - If an account exists
> for <email>, we sent it a link..." + orange "Can't find it? ... look in
> your Spam or Junk folder too" + **Open Gmail** / OK; errors get their
> own text (too-many-requests "Too many tries - wait about an hour",
> network-request-failed, invalid-email, user-not-found, user-disabled,
> timeout). The old 6-second snackbar and login's `_openGmailInbox` are
> gone (url_launcher import removed from login_screen.dart). **Open
> Gmail** = `MethodChannel('fly/background')` "openEmailApp"
> (MainActivity.kt): the Gmail app (`getLaunchIntentForPackage(
> "com.google.android.gm")`), else any email app
> (`makeMainSelectorActivity(ACTION_MAIN, CATEGORY_APP_EMAIL)`), else
> Dart opens mail.google.com in the browser; AndroidManifest.xml
> `<queries>` got `<package com.google.android.gm>` + an
> APP_EMAIL intent. APK recipe: `FlyDev-bn263082339.apk` (250 s), 5c NEW
> `Please look in your Spam or Junk folder too` True / OLD `Could not send
> reset email - try again.` False. Tested on dev: dialog + Open Gmail
> OK. Inbox instead of Spam needs Fly's own email domain (later).
> **Next (Ko: "1 then 2"):** step 2 = the reset link opens a Fly screen
> "New password" instead of Firebase's plain web page (Worker page +
> Android App Link on the Worker host + in-app screen with
> confirmPasswordReset + Firebase template action URL), then the prod APK
> for both._
>
> _6-7 Nov 2026 (confirmed by Ko on DEV - prod still to do, see the list
> at the end): **(a) release signing key + (b) the reset link opens Fly's
> own "New password" screen.** (a) Found: release APKs were signed with
> the DEBUG key (`signingConfig = debug`, Flutter's TODO) - Google Play
> refuses that, and App Links depend on the key. Ko made the upload key
> `C:\Users\AUNG\fly-keys\fly-upload.jks` (keytool, RSA 2048, 10000
> days, alias `upload`, CN=Aung, OU/O=Fly, Puchong, Selangor, MY) and
> `android/key.properties` (storePassword / keyPassword / keyAlias=upload
> / storeFile=C:/Users/AUNG/fly-keys/fly-upload.jks) - BOTH gitignored
> (android/.gitignore: key.properties, **/*.jks). **The .jks + password
> must be backed up in 2 places; losing them = no more Play updates.**
> Upload key SHA-256 = `9C:8A:67:9B:72:8B:DE:FD:A2:82:4F:1A:23:6F:17:9D:D9:
> AC:8C:A1:2F:61:A5:79:10:2D:E2:16:92:E5:B7:D9`.
> `android/app/build.gradle.kts` loads key.properties
> (signingConfigs.release); a *Release* build without it stops with
> "android/key.properties is missing" (debug runs don't need it). Changing
> the key means the phone can't UPDATE an old-key app: the first
> new-key APK needs Uninstall -> Install (data stays on the server). (b)
> Plan: point Firebase's email action URL at the Worker. The Console
> said "An error occurred updating action URL" even after adding
> `fly-dev-worker.chakaboycom.workers.dev` to Authentication -> Settings ->
> Authorized domains (it is still there, harmless); the Worker's new
> `GET /admin-auth-config?token=SEARCH_ADMIN_TOKEN[&set=1]` (reads / sets
> `notification.sendEmail.callbackUri` via the Identity Toolkit admin
> API) showed Google's real answer: **`EMAIL_TEMPLATE_UPDATE_NOT_ALLOWED`**
> - this project may not change its email templates' action URL. So the
> email keeps Firebase's own link
> `https://<project>.firebaseapp.com/__/auth/action?mode=resetPassword&
> oobCode=...` and THAT host is made an Android App Link: **Firebase
> Hosting** (new folder `firebase_hosting/` with its own firebase.json -
> NOT the FlutterFire firebase.json at the repo root; `ignore` has no
> "**/.*" so `.well-known` is uploaded) serves
> `/.well-known/assetlinks.json` (com.aungdev.fly + com.aungdev.fly.dev,
> upload key SHA-256) + a small index.html; Firebase's reserved
> `/__/auth/action` page keeps working for computers / no app. Firebase
> CLI 15.35.0 on Ko's PC, logged in as starlayaungmim32680@gmail.com;
> deploy = `cd firebase_hosting; firebase deploy --only hosting --project
> fly-dev-58b29; cd ..` (dev done 6 Nov). AndroidManifest.xml:
> MainActivity intent-filter `autoVerify` https host `${authLinkHost}`
> pathPrefix `/__/auth/action` + meta-data `flutter_deeplinking_enabled`
> = false; build.gradle.kts `manifestPlaceholders["authLinkHost"]` = prod
> `aung-1756e.firebaseapp.com`, dev `fly-dev-58b29.firebaseapp.com`.
> MainActivity.kt: channel `fly/links` - a link that started the app is
> kept as pendingAuthLink until Dart calls "takeAuthLink"; a link while
> running (onNewIntent, singleInstance) is sent as "onAuthLink"; only
> https paths `/__/auth/action` or `/auth-action`. New
> `lib/screens/new_password_screen.dart`: `AuthLinks.init(_navigatorKey)`
> (main.dart, after runApp) opens `NewPasswordScreen(code)` for
> mode=resetPassword (waits for the Navigator on a cold start) -
> verifyPasswordResetCode -> "Set a new password for <email>", two
> fields, confirmPasswordReset, then signs straight in (signs out a
> different signed-in account first), pops to the first screen and shows
> "Password changed - welcome back!"; expired / used link -> "This link
> has expired" + "Send me a new link"; sign-in failing after the save ->
> "Password changed - Log in with your new password". The Worker ALSO got
> `/.well-known/assetlinks.json` (+ Variable `ANDROID_SHA256_EXTRA`) and a
> Fly-styled `/auth-action` web form (Identity Toolkit
> accounts:resetPassword from the page) - unused while the action URL
> can't be changed, kept for when Fly has its own domain. Firebase
> template (fly-dev): Sender name `Fly`. Root `.gitignore` got `*.apk`.
> APK: `FlyDev-bn263110006.apk` (244 s, first build with the upload key).
> Ko on dev: OK (link in Gmail -> Fly Dev -> New password -> signed in).
> **Prod DONE 7 Nov 2026 (confirmed by Ko):** Worker deployed to
> livekit-token-worker; `firebase deploy --only hosting --project
> aung-1756e` (assetlinks.json checked in the browser); aung-1756e ->
> Templates -> Password reset: Sender name `Fly`, Reply to
> chakaboycom@gmail.com (action URL left as Firebase's); prod APK
> `Fly-bn263110038.apk` (230 s, upload key - checked with apksigner:
> SHA-256 9c8a679b...92e5b7d9), old Fly uninstalled first, reset link ->
> Fly -> New password -> signed in. The deploy cache
> `firebase_hosting/.firebase/` is now gitignored (it was committed once
> in 7985bfb, removed with git rm --cached). **At Play Console time:** add
> Play's App signing key SHA-256 to `firebase_hosting/public/.well-known/
> assetlinks.json` (redeploy both projects) and to the Worker Variable
> `ANDROID_SHA256_EXTRA`, or App Links stop working for Play installs._
>
> _7 Nov 2026 - **Sky Pass profile, Phase 1** (confirmed by Ko on DEV,
> `FlyDev-bn263111502.apk`, 308 s; 5c NEW `Flying since ` True / OLD
> `Could not send reset email - try again.` False). Ko wanted his own
> profile to look like no other app; he picked "A (Sky) + C (Fly Pass)"
> combined, and asked that the time works per country (world app). New
> `lib/screens/sky_pass.dart`: `SkyBackdrop` (animated sky by the
> phone's clock - dawn 05-10, day 10-16, evening 16-19, night 19-05; sun
> / crescent moon, drifting clouds, twinkling stars at night, a small Fly
> plane with a contrail crossing every 48 s; re-checks the phase every
> minute), `SkyClockChip` ("Daytime sky - 15:20"), `ThoughtCloud` (Sky
> Note as a white cloud with thinking puffs; "+ Share a thought" when
> empty on my own profile), `FlyPassCard` (glass boarding pass: photo,
> PASSENGER name, "Flying since <Mon yyyy>" from Firebase Auth
> `metadata.creationTime` - users docs have no createdAt; POSTS /
> FOLLOWERS / FOLLOWING; dashed tear line with notches; SEAT `flySeatFor`
> + FLIGHT `flyCodeFor` = FNV hash of the uid, always the same for one
> person; decorative QR; Edit pill -> EditProfileScreen),
> `SkyPassHeader`, `skyPhaseFor`, `skyTimeFor(offsetMinutes)`,
> `skyTopColor` (AppBar = sky top colour), `saveMyTimezoneOffset`.
> profile_screen.dart: header replaced by the Sky Pass, email no longer
> shown, Logout icon removed from the AppBar (now 🪙 / 🔖 / ⚙ / ⋮), "On
> this day" banner moved under the pass, `_profileStat` / `_logout`
> removed. settings_screen.dart: red **Log out** row at the bottom (with
> my email under it, same confirm dialog). main.dart `_ensureUserDoc`:
> new docs get `tzOffsetMin`, existing docs are updated only when the
> offset changed (owner write, no rules change). `SkyNoteBubble` stays
> for public_profile_screen.dart until Phase 3. **Next:** Phase 2 =
> share the pass as an image with a real QR (qr_flutter + share_plus);
> Phase 3 = other people's profiles in the OWNER's sky (`tzOffsetMin`,
> fallback = viewer's time) + "Flying since" from `termsAcceptedAt`. Ko
> asked (7 Nov) about real weather in the sky (rain / clouds / sun) -
> built the same day, see the next entry._
>
> _7 Nov 2026 - **Sky Pass: real weather in MY profile's sky** (confirmed
> by Ko on DEV, `FlyDev-bn263111546.apk`, 216 s; 5c NEW `Data: MET
> Norway.` True / OLD `Could not send reset email - try again.` False;
> first real answer: "Partly cloudy - 16:49 - 30°" in Puchong). Worker:
> new authed `POST /weather` (`handleWeather`): area = Cloudflare's
> `request.cf.latitude/longitude` (from the internet connection - NO
> location permission in the app; with a VPN it is the VPN's area),
> rounded to 0.1° (~10 km) first, never saved or returned; weather =
> MET Norway Locationforecast 2.0 compact (free, commercial use OK, CC BY
> 4.0, User-Agent `FlyApp/1.0 <worker>/privacy`), symbol_code ->
> `weatherConditionFrom` -> clear / partly / cloudy / rain / thunder /
> fog / snow / unknown, + tempC. Cache 30 min per square: Worker memory
> + D1 table `weather_cache` (k, data, at) in SEARCH_DB, created by the
> Worker itself. Privacy page (/privacy, "Last updated: 7 November
> 2026"): new bullets Time zone + Weather on your profile, MET Norway in
> the providers list. App (sky_pass.dart): `SkyWeather`,
> `SkyWeatherInfo`, `WeatherService` (ValueNotifier `current`, refresh
> at most every 30 min - on open, every 10 min while open, on resume),
> `_skyColors` (bad weather turns the phase colours grey), painter draws
> partly (cloud over sun/moon), cloudy (7 big grey clouds), rain
> (slanted drops), thunder (heavy rain + 2 flashes and a bolt every 8 s,
> no plane), fog (drifting bands, no plane), snow (wobbling flakes);
> stars / sun / moon only when clear or partly. `SkyClockChip` shows
> "Rainy - 15:20 - 28°" etc.; tap = SnackBar "Weather near you, from
> your internet connection. Data: MET Norway." (the CC BY credit);
> **dev app only: long-press the chip cycles all 7 weathers** (testing).
> `SkyPassHeader(showWeather: true)` only on my own profile -
> other people's profiles never show weather (it would hint where they
> live). profile_screen.dart AppBar = PreferredSize +
> ValueListenableBuilder so its colour follows the weather too. **Prod
> still to do** (Worker deploy to livekit-token-worker + prod APK) - do
> it together with the rest of Sky Pass. Next: Phase 2 (share the pass
> as an image with a real QR)._
>
> _7 Nov 2026 - **Sky Pass Phase 2: real QR, share / save the pass, and
> Fly's own QR scanner** (confirmed by Ko on DEV with both phones,
> `FlyDev-bn263111922.apk`, 238 s, 194.6 MB - +15 MB for CameraX + ML
> Kit barcode; 5c NEW `Tap anywhere to close` True / OLD `Could not
> send reset email - try again.` False). **Profile link** =
> `https://<project>.firebaseapp.com/u/<uid>` (`AppConfig.linkHost`,
> `AppConfig.profileLink(uid)`, `AppConfig.profileUidFromLink(text,
> {anyFlavor})` - uid must match `^[A-Za-z0-9]{10,40}$`). Android App
> Link: AndroidManifest.xml got a 2nd `<data>` pathPrefix `/u/` in the
> same autoVerify filter (same host = same assetlinks.json, nothing to
> add); MainActivity.kt `authLinkFrom` also passes `/u/`;
> new_password_screen.dart `AuthLinks._open` -> `_openProfile(uid)` ->
> PublicProfileScreen (only when signed in; waits for the navigator on
> a cold start). Firebase Hosting: `firebase.json` rewrite `/u/**` ->
> new `public/u.html` (Fly-styled "Open in Fly" page for browsers /
> phones without Fly: Android gets an `intent://...;package=...;
> S.browser_fallback_url=<Play page>` link, dev host -> the .dev
> package; noindex; nothing about the person is loaded). Deployed to
> fly-dev-58b29 only. sky_pass.dart: `FlyPassCard(qrData, onShare,
> onScan, blur)` - real QR (`qr_flutter`, dark modules on a white
> square, `_FlyQr`), **tap the small QR = `showBigFlyQr`** (QR ~72% of
> the screen width + name, "Scan with Fly to open my profile", tap
> anywhere to close); header buttons [scan icon] [Share] [Edit] with
> "FLY PASS" in an Expanded (fades on small phones);
> `showFlyPassShareSheet` = preview of `_ShareCard` (my sky + weather,
> "Fly - BOARDING NOW", the pass without blur because
> RenderRepaintBoundary.toImage can't see behind a BackdropFilter,
> "Scan to fly with me on Fly"), captured at pixelRatio 3 -> **Share**
> (share_plus shareXFiles PNG + text "Fly with me! <link>") / **Save**
> (gal putImageBytes, album Fly) + "Scan a friend's pass". New
> `lib/screens/pass_scanner_screen.dart` (`PassScannerScreen`,
> `openPassScanner`): `mobile_scanner` ^7.0.1 (QR only,
> DetectionSpeed.noDuplicates), full-screen camera (Stack fit expand,
> every layer Positioned - the first build showed the camera only in a
> strip at the top), dimmed outside a window with Fly-gradient corners
> and a ✈ scan line, torch button, **Choose from gallery**
> (image_picker + `analyzeImage`), haptic + pushReplacement to the
> profile; other flavor's pass / other QR -> orange message; camera
> permission asked by mobile_scanner when the scanner opens, denied ->
> "Open settings" (permission_handler); stop/start on app pause/resume.
> pubspec: `qr_flutter: ^4.1.0`, `mobile_scanner: ^7.0.1`. An older
> phone with a Fly Dev from before the upload key (6 Nov) said "App not
> installed as package conflicts with an existing package" - uninstall
> Fly Dev once (dev data is in Firebase) and install again. **Prod still
> to do for all of Sky Pass:** Worker -> livekit-token-worker,
> `firebase deploy --only hosting --project aung-1756e` (u.html +
> rewrite), prod APK. Next: Phase 3 (other people's profiles in the
> owner's sky)._ (Follow-up 7 Nov: `firebase_hosting/firebase.json` with
> the `/u/**` rewrite had not been copied in at first - committed in
> 191b42f and redeployed to fly-dev; the page shows on
> https://fly-dev-58b29.firebaseapp.com/u/<anything>.)
>
> _7 Nov 2026 - **Sky Pass Phase 3: other people's profiles** (confirmed
> by Ko on DEV, `FlyDev-bn263112121.apk`, 234 s, clean build; 5c pair =
> the last text change, `Tap anywhere to close` True / `Could not send
> reset email - try again.` False - Phase 3 adds no text, the phone
> test is the proof). public_profile_screen.dart: the old header
> (avatar, name, SkyNoteBubble, stats `_StatColumn` / `_CountStat` -
> both removed) is now `SkyPassHeader(offsetMinutes: users.tzOffsetMin)`
> = THEIR sky by THEIR clock (no tzOffsetMin yet = my clock), **never
> their weather** (privacy), chip e.g. "Night sky - 20:47";
> `ThoughtCloud` read-only and still only for people who follow them;
> `FlyPassCard(online: isUserOnline -> SparkleStarBadge on the photo,
> flyingSince: users.termsAcceptedAt, qrData: their profile link - tap =
> big QR)`, no Edit/Share/Scan buttons; AppBar = PreferredSize +
> StreamBuilder on their users doc -> `skyTopColor` of their phase.
> Friend / Follow / Message / calls / Report / Block / grid unchanged,
> under the pass. `SkyNoteBubble` (profile_screen.dart) is no longer
> used anywhere. **Moon fix:** the crescent used to be a moon with a
> sky-coloured disc on top - the disc showed as a dark circle on the
> gradient; then the round glow showed through the cut-out. Now the
> crescent is a real cut-out (`Path.combine(difference)`) and its glow
> is a blurred copy of the crescent (MaskFilter.blur r*0.7); the sun
> keeps its round glow. Two builds in this round skipped 5a (122-124 s)
> and the first one still had the old moon - always 5a. **Sky Pass is
> done on DEV. Prod (all phases together):** 1) Worker -> Cloudflare
> livekit-token-worker (POST /weather + privacy page), 2) `cd
> firebase_hosting; firebase deploy --only hosting --project
> aung-1756e; cd ..` and check https://aung-1756e.firebaseapp.com/u/test1234567890,
> 3) prod APK (5a-5e, --flavor prod)._
>
> _**Sky Pass prod DONE 7 Nov 2026 (confirmed by Ko on both phones):**
> Worker deployed to livekit-token-worker (POST /weather + privacy page
> "Last updated: 7 November 2026"); `firebase deploy --only hosting
> --project aung-1756e` (3 files: index.html, u.html, assetlinks.json);
> prod APK `Fly-bn263112204.apk` (232 s, 5c NEW `Scan to fly with me on
> Fly` True / OLD `Could not send reset email - try again.` False),
> installed as an Update (never uninstall prod). 5a note: Remove-Item
> build failed once ("classes.dex ... used by another process") right
> after the daemon stop - `flutter clean` then deleted build; next time
> `Start-Sleep -Seconds 5; Remove-Item build -Recurse -Force` until
> `Test-Path build` is False. **Open issue - Chrome "Dangerous site" on
> https://aung-1756e.firebaseapp.com/u/...** (prod only; the same u.html
> on fly-dev, the prod root page and /.well-known/assetlinks.json are
> fine; Transparency Report for the host = "No available data"). Phones
> with Fly are not affected (App Link opens Fly directly; the in-app
> scanner never uses a browser) - only people WITHOUT Fly who open a
> pass link in a browser see the warning. Reported as a false positive
> on 7 Nov 2026 22:02 via safebrowsing.google.com/safebrowsing/
> report_error ("Submission was successful"). **To do:** re-open the
> link after 2-3 days; if still red after ~1 week: verify
> aung-1756e.firebaseapp.com in Google Search Console (HTML file in
> firebase_hosting/public, deploy) -> Security issues -> Request
> review, or move the profile path (needs an app update)._
>
> _7-8 Nov 2026 - **Home stories bar = "Flight Path"** (Ko picked idea
> C of 3 mockups; confirmed by Ko on DEV, `FlyDev-bn263112331.apk`; 5c
> NEW `Add story` True / OLD `Create story` False - note: a 5c string
> must be ASCII only, `Your story flies here...` has a ✈ and is stored
> as UTF-16 in libapp.so, so Select-String said False on a good build).
> story_screen.dart: the Facebook-style tall cards (`_CreateStoryCard`,
> `_StoryCard`, `_StoryCardFrame`, `_kStoryCard*`) are gone; bar height
> 182 -> **120**. `_FlightPathPainter`: a ✈ (glow + bob) at the start
> and a dashed Catmull-Rom route through every stop, dashes flowing
> (`_flow`, 3 s), fading out after the last stop. `_stopCenter(i)` =
> x 64 + 80*i, y 44 + 13*sin(i*1.3+0.6). Stop 0 = `_AddStoryStop` (my
> photo + gradient "+", "Add story" -> addStory). `_StoryStop` = the
> person's LATEST story picture (`_storyPreviewUrl`, video thumbnail)
> in the circle, slowly zooming/drifting while unseen (`_drift`, 6 s
> reverse), small profile-photo badge bottom-left, ▶ badge for video,
> segmented gradient ring + glow while unseen, grey ring + still
> picture once seen, name + age ("34m") below. No real video in the
> circles on purpose (many players next to the feed = slow / battery).
> **Seen state = `StorySeen`** (shared_preferences `storySeen_v1`, uid
> -> newest createdAt ms seen, entries older than 2 days dropped);
> StoryViewerScreen marks a person seen on open and on every page change
> (`_markSeen`). Order: my stories, then unseen, then seen. No stories =
> "Your story flies here for 24 hours ✈" next to Add story. Viewer and
> prefetch unchanged. Not on prod yet. Next idea from Ko (8 Nov): mood
> emojis floating in the bar's empty black area by the story's feeling._
>
> _8 Nov 2026 - **Story mood** (Ko picked idea A = the poster picks the
> feeling, not AI; confirmed by Ko on DEV with both phones,
> `FlyDev-bn263120028.apk`, 259 s; 5c NEW `How do you feel?` True / OLD
> `Create story` False). New `lib/screens/story_mood.dart`:
> `kStoryMoods` (happy 😄, love 😍, party 🎉, cool 😎, sleepy 😴,
> thinking 🤔, sad 😢, angry 😡), `storyMoodById`, `pickStoryMood`
> (bottom sheet "How do you feel?" + Skip; closing = no mood, the story
> still posts), `MoodStop`, `StoryMoodPainter` (4 emojis per stop, each
> mood its own motion: bounce up / sway up / burst + spin / drift up /
> glide sideways / fall like tears / shake around the circle / orbit;
> 8 s loop; emojis faded by text alpha, TextPainters cached by emoji +
> size + alpha step - no saveLayer). story_screen.dart: addStory asks the
> mood after the effects step, before the upload spinner, saved as
> `stories/{id}.mood` (field left out when skipped; the stories create
> rule already allows any field - no rules change); StoriesBar draws the
> painter behind the stops (`_moodT`), the newest story WITH a mood
> decides, opacity 0.45 once seen; the viewer header shows "😢 Sad"
> after the age. 5a now has `Start-Sleep -Seconds 5` before Remove-Item
> (the dex files were still locked right after the daemon stop). Not on
> prod yet (Flight Path + mood go together)._
>
> _(Replaced on 19 Nov 2026 by the "Fly Dock" bar - see the 19 Nov entry.)_
> _8 Nov 2026 - **Bottom bar = "Sky Horizon" + "Neon Hologram" icons**
> (Ko picked idea C of 6 bar mockups, then icon set F1 "the future look"
> for every tab; confirmed by Ko on DEV, `FlyDev-bn263122011.apk`, 307 s;
> no new text - 5c stale check `How do you feel?` True / `Create story`
> False, the phone is the proof). main_navigation_screen.dart:
> `_buildHorizonBar` (LayoutBuilder + Stack, height 58*scale = same as
> the old bar so the feed's "views"/caption rows are not covered - a
> first build at 64 covered "8 views"): `_HorizonPainter` = dark sky
> under a quadratic curve (`_kHorizonEdge` 28 at both ends, control
> `_kHorizonPeak` -8, middle ~10) with a cyan -> blue -> violet neon line
> (blurred copy under it); `_horizonY(t)` = the same curve; the active
> tab sits ON the line (AnimatedPositioned, easeOutBack) with its name
> under it, the others 18 below; a radial "sun" in the tab's colour
> glides behind the active tab (AnimatedPositioned + ColorTween, hidden
> on Upload); Upload = dark glass circle on the top of the curve with a
> violet neon rim (white when on Upload) and the Star Jet inside;
> `_onMenuTap` (haptic, Live -> Go Live dialog), `_menuIcon` (+ Chat
> unread badge). The old orbiting dot and its always-running
> `_rotationController` are gone; `_navFx` (4 s repeat) drives the
> icons. New `lib/screens/nav_icons.dart`: `FlyNavIcon(kind, active,
> size, motion)`, `FlyNavKind` home / chat / upload / profile / live,
> hand-drawn on a 40x40 grid (CustomPainter): Hex Portal, Signal Bubble
> (wave moves when active), Star Jet (orbit ring turns), Face Scan (scan
> line runs when active), Radar (arm sweeps when active); silver
> `kNavSilver` when not selected, Fly gradient + blur glow when
> selected. The `'icon'` entries in `_menuItems` are no longer drawn.
> Not on prod yet (goes with Flight Path + mood)._
>
> _8 Nov 2026 - **Day Scene = the story bar's background** (Ko: nature
> instead of the black area - a different picture every day, never a
> 7-day loop, the whole world in one build, no religious buildings
> because religions differ per country, national days per country;
> confirmed by Ko on DEV, `FlyDev-bn263122136.apk` then
> `FlyDev-bn263122215.apk` (night brighter, land bigger, moon path);
> 5c NEW `Merdeka Day` True / OLD `Create story` False). New
> `lib/screens/day_scene.dart`: `DayScene` = `SkyBackdrop(weather,
> showPlane: false)` (the Sky Pass sky by the phone's clock + real
> weather) + `_LandscapePainter` + fireworks + a light bottom shade for
> the names. `DaySceneSpec.forDay(local date, SkyWeatherInfo)` - seed =
> FNV hash of "y-m-d-country", so everyone in one country sees the same
> scene on one day and a new one the next: terrain (mountains / hills /
> sea / lake / forest / fields / city / dunes / snowfield), tree (pine /
> round / palm / cactus / bare), flowers, life (birds / butterflies /
> balloons / kites by day, fireflies at night). Climate from the Worker:
> tropical = palms + sea/hills, arid = dunes + cactus/palm, polar =
> snowfield + pine, temperate winter (Dec-Feb north, Jun-Aug south) =
> snow + pine/bare. Nature and plain buildings only - no religious or
> cultural symbols. Moon (or sun) path on sea / lake under x 84% (82%
> evening) only when the sky shows the sun/moon (clear / partly /
> unknown). National days: `kNationalDays` (ISO country -> [month, day,
> name], fixed-date happy days of ~100 countries, no solemn or
> contested ones; MM 4 Jan + 12 Feb, MY 31 Aug + 16 Sep) + New Year
> 1 Jan for everyone -> fireworks + "🎆 Happy ...!" chip. 5-minute timer
> (phase / midnight) + `WeatherService.refresh()`. Dev only: long-press
> the story bar = next day's scene + SnackBar "Day +n: terrain · tree ·
> life" (every 5th = national-day preview; `daySceneDebugShift`).
> story_screen.dart: StoriesBar = GestureDetector(dev long-press) ->
> Stack[DayScene, `_buildRoute` (the old StreamBuilder; the scene stays
> put while the stops scroll)]. sky_pass.dart: `SkyWeatherInfo` +
> `country` / `zone` / `south`, `SkyBackdrop(showPlane)`. **Worker**
> `/weather` now also returns `country` (cf.country), `zone`
> (`weatherGeo`: arid if ARID_COUNTRIES and |lat| < 50, tropical |lat| <
> 23.5, polar >= 60, else temperate) and `south` (lat < 0) - hints only,
> never the location; privacy page "Weather and scenery", "Last
> updated: 8 November 2026". Deployed to fly-dev-worker only. **Prod
> (all together):** 1) Worker -> livekit-token-worker, 2) prod APK
> (5a-5e, --flavor prod) = Flight Path + mood + bottom bar + Day Scene._
>
> _**Flight Path + Story mood + Sky Horizon bar + Day Scene - prod DONE
> 8 Nov 2026 (confirmed by Ko: "everything is fine"):** Worker
> (`/weather` + country / zone / south, privacy "Last updated: 8 November
> 2026") deployed to livekit-token-worker; prod APK `Fly-bn263122249.apk`
> (235.8 s, 5c NEW `Merdeka Day` / `How do you feel?` / `Add story` all
> True, OLD `Create story` False), installed as an Update. Root
> `firebase.json` had been overwritten by the hosting config by mistake
> (commit 2918e7f) - restored from 84be34d in 409534b; the hosting config
> lives ONLY in `firebase_hosting/firebase.json`. Prod has no long-press
> scene change (dev only, by design) - the scene changes by itself after
> midnight, one per day per country._
>
> _8 Nov 2026 - **Upload chooser = "Star Jet Orbit"** (Ko picked idea B
> of 3 mockups; confirmed by Ko on DEV, `FlyDev-bn263122333.apk`, 287 s;
> 5c NEW `Tap a planet to start` True / OLD `Full-screen vertical`
> False). New `lib/screens/upload_orbit.dart`: `UploadOrbit(onPlanet,
> onStory, onGoLive)` = live sky (`SkyBackdrop(weather, showPlane:
> false)`) + "Launch something" / "Tap a planet to start" + the Star Jet
> core (`FlyNavIcon(upload, active)` big, breathing violet glow, "CREATE")
> inside 2 rings (`_RingsPainter`: dashed violet outer, thin cyan inner
> with 3 little moons) + 4 planets (`kUploadPlanets`) circling slowly
> (48 s turn, labels stay upright): Record Short (pink, camera, 9:16),
> Record Video (blue, camera, 16:9), Video from Gallery (cyan), Short
> from Gallery (amber). Tap = the planet flies into the core (420 ms,
> core flashes), then `_chooseType(type, source:)` - the old "Record a
> video / Choose from gallery" sheet is skipped (`_pickVideoFile(preset)`;
> the "change video" button still shows the sheet). Under the orbit:
> Story (`addStory`) + Go Live shortcuts, hidden when Upload was opened
> for a sound or a video reply. Go Live = `goLiveSignal` (upload_screen.dart)
> -> main_navigation_screen.dart `_onGoLiveSignal` -> `_startLiveFlow`
> (same dialog as the Live tab). upload_screen.dart: chooser = Stack
> under a transparent app bar (`extendBodyBehindAppBar` while choosing);
> `_buildChoiceCard` gone; the sound row is `_buildSoundStatus()` (also
> shown over the orbit for "Use this sound"). Not on prod yet._
>
> _9-10 Nov 2026 - **Record camera: Fly Looks + Beauty + camera fixes +
> GPUPixel Beauty Lab** (all DEV only, not on prod; Ko tested each build on
> his phone; last dev build `FlyDev-bn263140008.apk`). Ko wants a TikTok-
> level camera; plan: Filters -> record tools -> screen effects -> face
> AR -> background, and for beauty the free GPUPixel engine.
> 1) **Fly Looks** (`lib/screens/video_filters.dart`, new): 23 colour looks
> `kFlyFilters` (the 5 old ids none/warm/cool/bw/vintage keep their exact
> matrices) + `FilterSwatch` thumbnails. Saved as the same `filterType`
> string, now `"<id>|b<0-100>|s..|g..|r..|n.."` (b colour beauty, s smooth,
> g glow/bright, r rosy, n night; `makeLook` / `lookParam` / `withFilter`).
> Played back everywhere through `FlyLook(look, child)` (feed
> `home_video_post.dart`, story viewer, upload + effects previews, photo
> effects, camera) = colour matrix + "lighten-blur" beauty (BackdropFilter
> blur of a darker copy, BlendMode.lighten = fills pores, + a dim
> BlendMode.screen glow; `Stack(fit: passthrough)`). Old app versions show
> unknown looks as no filter (`?? none`). `kVideoFilterMatrices` is now
> built from `kFlyFilters`; use `videoFilterMatrix(look)`.
> 2) **GPU shader `shaders/fly_beauty.frag`** (bilateral skin smoothing,
> glow, rosy, night) works ONLY with Impeller. Test: dev app with Impeller
> ON (temporary src/dev/AndroidManifest.xml) -> the shader ran, BUT the
> FullScreenVideoScreen ghost / duplicated action bar CAME BACK -> removed
> again, Impeller stays OFF everywhere, `FlyBeautyEngine.kUseGpuShader =
> false` (shader kept for the future; pubspec `shaders:` entry).
> 3) **Camera = `camera_android`** (pubspec `camera_android: ^0.10.10`,
> overrides the default CameraX): with CameraX `stopVideoRecording()`
> never finished on Ko's phone (TimeoutException after 10 s - the stop
> button "did nothing"). Stop now has a 10 s timeout + SnackBar "Could not
> stop the recording: ...".
> 4) **Record camera UI** (`face_filter_camera_screen.dart`): Filters tab
> (swipe left/right on the preview changes look, name flashes) / Faces tab
> (old emoji stickers, "Faces show on the camera only for now"); right
> tools Timer 3/10 s countdown, Beauty (Off / Natural default / Glow /
> Doll + Smooth / Bright / Rosy + Night auto/on/off from the Y-plane
> brightness), Light (exposure slider + white "Ring light" frame), Grid;
> record ring + "0:12 / 60s", auto-stop at 60 s; 720p
> (ResolutionPreset.high); top bar pinned to the top. The look string goes
> to the effects screen (`FaceFilterCameraScreen.takeLook()` ->
> `VideoEffectsScreen(initialFilterType:)`).
> 5) **Beauty Lab = GPUPixel test** (dev app only, Upload app bar flask
> button -> `lib/screens/beauty_lab_screen.dart`): GPUPixel v1.3.1
> (github.com/pixpark/gpupixel, Apache-2.0; `android/app/libs/
> gpupixel-release.aar`, `"devImplementation"(files(...))` in
> build.gradle.kts, `proguard-rules.pro` keeps `com.pixpark.gpupixel.**`).
> v1.3.1 has NO SinkSurface: Camera2 YUV -> RGBA -> rotate -> FaceDetector
> (mars-face-kit landmarks) -> Lipstick -> Blusher -> BeautyFace
> (skin_smoothing, whiteness) -> FaceReshape (thin_face /16, big_eye /4) ->
> SinkRawData -> Bitmap drawn on a Flutter SurfaceTexture (Texture widget,
> mirrored in Dart). Native: `android/app/src/dev/kotlin/com/aungdev/fly/
> BeautyLab.kt` (channel `fly/beauty_lab`: start/set/fps/stop), prod stub
> `src/prod/kotlin/.../BeautyLabRegistrar.kt`, registered in
> MainActivity.configureFlutterEngine. Result on Ko's phone: **25 fps,
> face clearly slimmer, lipstick on the lips, smooth skin - Ko: "not far
> from TikTok", go on.** Dev APK +9.6 MB. Open points: picture too bright
> with a bright background (exposure), lipstick strong, lab layout (top
> row centred, Blush row cut). mars-face-kit is a closed binary without
> its own licence file - check before prod.
> **Next:** GPUPixel recording (processed frames -> MediaCodec H.264 +
> AudioRecord AAC -> MediaMuxer mp4, beauty baked into the file) and make
> it the Record camera (keep looks / timer / light / 60 s)._
>
> _11-14 Nov 2026 - **GPUPixel Record camera (dev): recording with beauty
> in the file, TikTok-style UI, Glam, low light, Ring light = front
> flash** (DEV only, prod still uses FaceFilterCameraScreen; Ko tested
> every build, last `FlyDev-bn263180047.apk`; Ko: video smooth, works).
> 1) **`BeautyRecorder.kt`** (new, `android/app/src/dev/kotlin/com/aungdev/
> fly/`): the SAME beautified Bitmap that goes to the preview is drawn
> (lockHardwareCanvas) on a MediaCodec H.264 input Surface (6 Mbps, 30 fps
> nominal, I-frame 1 s) + AudioRecord CAMCORDER 44.1 kHz mono AAC 128 k on
> its own thread -> MediaMuxer mp4 (`cacheDir/flycam_<ts>.mp4`),
> timestamps from System.nanoTime. The beauty is baked into the video:
> every viewer sees it, nothing to apply at playback.
> 2) **`BeautyLab.kt`** channel `fly/beauty_lab` now: start {front} ->
> {textureId,width,height,front}, set {smooth,white,thin,eyes,lips,blush},
> switchCamera, setExposure {-1..1 = EV range}, startRecording {audio},
> stopRecording -> path, stats (dev read-out), screenBright {on}, fps,
> stop. Camera2 TEMPLATE_RECORD, <=1280x720 YUV, CONTINUOUS_VIDEO AF,
> FACE_PRIORITY scene mode when supported. Slider scales: whiteness x0.4,
> lipstick x0.6, thin_face /12, big_eye /3 (were /16, /4 - raised for
> Glam). **Do NOT add GPUPixel CONTRAST_FILTER** (or other non-beauty
> GPUPixel filters) to the chain: CONTRAST_FILTER crashed the app natively
> as the camera opened (13 Nov) - removed.
> **Light / fps logic (tuned with Ko's phone read-out):** bright = 24-30
> (or best up-to-30) fps, EDGE_MODE_HIGH_QUALITY, NR FAST. A capture
> callback (`lightWatch`) watches SENSOR_SENSITIVITY / EXPOSURE_TIME:
> ISO >= min(isoMax/2,1600) (or shutter >= 28 ms with ISO >= half that)
> for 20 frames -> LOW: 24-24/24-30 fps, EDGE FAST, NR HIGH_QUALITY; back
> after 45 frames at ISO <= 30 % of that. Ko's front camera: ISO max 3200,
> ranges 10-10 8-15 15-15 8-24 24-24 8-30 30-30. A test with 8-30 gave
> 1/25 s but bad motion blur and ISO still at max (room too dark for the
> front camera) -> LOW is capped at ~1/24 s; dark rooms need light.
> 3) **`lib/screens/gpu_camera_screen.dart`** (`GpuCameraScreen`, new) =
> the dev Record camera (`upload_screen.dart`: `AppConfig.isDev ?
> GpuCameraScreen() : FaceFilterCameraScreen()`). TikTok-style clean
> screen: right column Flip / Timer (3/10 s) / Beauty / Filters / Light /
> Grid; ONE bottom panel at a time (`_panel` 0 none 1 Beauty 2 Filters
> 3 Light), tap the camera to close it; when closed only "<look> · Beauty
> on" + the record button. Beauty panel: presets Off / Natural (default)
> / Glow / Doll / **Glam** (smooth 1, white .6, slim 1, eyes .85, lips .45,
> blush .4) + Night chip, 6 items (Smooth / White / Slim / Eyes / Lips /
> Blush, pink ring = in use) with ONE slider for the selected item
> (moving it = Custom, `_custom = -1`). Filters panel = the 23 Fly Looks
> (+ swipe left/right on the camera); the look + Night go in the look
> string and are applied at playback as before. Light panel: exposure
> slider + **Ring light = TikTok front flash** (56 px white frame + screen
> brightness 1.0 via `screenBright`, reset on off / dispose). Front
> preview mirrored in Dart. Record ring, auto-stop 60 s, then
> `FaceFilterCameraScreen.lastLook = _look; Navigator.pop(XFile(path))` ->
> the usual Trim -> Effects -> Post. Dev read-out at the top (ISO /
> shutter / fps / LOW / fps ranges, `_stats` ValueNotifier, polled 1 s) -
> remove it before this camera goes to prod.
> Honest limits told to Ko: GPUPixel cannot make a "different face" like
> TikTok's AI Bold Glamour (that needs a generative model); ~20-25 fps
> processing; dark rooms stay grainy at ISO 3200 without the Ring light.
> **Next:** check the mars-face-kit licence, then GPUPixel camera on prod
> (AAR to `implementation`, move BeautyLab/BeautyRecorder to `src/main`,
> drop the prod stub, remove the dev read-out); later Face AR stickers /
> effects._
>
> _14 Nov 2026 - **GPUPixel camera made ready for prod** (code in BOTH
> flavors; confirmed by Ko on DEV `FlyDev-bn263182237.apk`, 350 s; 5c NEW
> `start on this phone. Please close it and try again.` True / OLD `Camera
> could not start: ` False / `lib\arm64-v8a\libmars-face-kit.so` present
> True; phone: camera opens without the ISO read-out, recorded + posted
> video has the beauty baked in). **No prod APK built yet.**
> 1) **mars-face-kit licence check:** the AAR has no LICENSE/NOTICE; in
> the GPUPixel repo (`ef552bf`) `third_party/mars-face-kit/` (headers
> "Created by PixPark", SDK v0.0.2, closed `.so` + `face_det` /
> `face_align` `.mars_model`) has no licence of its own, and the README
> says the whole repository is Apache-2.0 -> reasonably covered by
> Apache-2.0, but nothing explicit for the binary/models (training data
> unknown). Upstream **issue #253** ("Licensing clarification for bundled
> Mars Face Kit binaries and models", opened 21 Oct 2026) asks exactly
> this - still Open, no maintainer answer (checked by Ko 14 Nov). Ko chose
> **way 1**: go ahead on Apache-2.0, watch #253, decide finally before the
> Play Store release (other ways: wait; or swap the detector for ML Kit
> face mesh). Apache-2.0 needs the licence text in the app -> To-do.
> 2) **Native moved to `src/main`:** `git mv` of `BeautyLab.kt` +
> `BeautyRecorder.kt` from `android/app/src/dev/kotlin/com/aungdev/fly/`
> to `android/app/src/main/kotlin/com/aungdev/fly/` (comments only
> changed); prod stub `src/prod/kotlin/.../BeautyLabRegistrar.kt` DELETED
> (`src/prod` is empty now - two `BeautyLabRegistrar` objects would be a
> Kotlin redeclaration error). `build.gradle.kts`:
> `implementation(files("libs/gpupixel-release.aar"))` (was
> `"devImplementation"`); `proguard-rules.pro` comment (keep rule needed
> by both flavors). MainActivity comment only. Prod APK grows ~9.6 MB.
> 3) **Dev read-out removed:** `gpu_camera_screen.dart` no longer has
> `_stats` / `_statsTimer` / `_pollStats` / the top-centre ISO box;
> BeautyLab.kt no longer has the `"stats"` channel method nor
> `lastIso` / `lastExpNs` / `fpsAll` (the low-light logic - `lightWatch`,
> `isoMax`, `fpsLow`, 20 / 45 frames - is unchanged). A camera that can't
> start (e.g. an x86 device: the AAR has only arm64-v8a / armeabi-v7a, the
> `start` call catches the `UnsatisfiedLinkError`) now shows "The camera
> couldn't start on this phone. Please close it and try again." instead of
> the raw error.
> 4) **`upload_screen.dart`: BOTH flavors open `GpuCameraScreen`** for
> Record (the `AppConfig.isDev ? GpuCameraScreen() :
> FaceFilterCameraScreen()` switch is gone). `FaceFilterCameraScreen`
> stays in the code (`lastLook` / `takeLook()` / `kMaxRecording` are used
> from it) but is no longer opened. The Beauty Lab flask button stays
> **dev only** (`AppConfig.isDev && choosing`). Impeller stays OFF.
> **Next:** Open-source licences page (GPUPixel Apache-2.0) before any
> prod release of this camera, then the prod APK (5a-5e, `--flavor prod`);
> later Face AR stickers / effects._
>
> _15 Nov 2026 - **Settings -> Open-source licenses** (confirmed by Ko on
> DEV `FlyDev-bn263182359.apk`, 235 s; 5c NEW `Software Fly is built with`
> True + `The LibYuv Project Authors` True / OLD `Camera could not start: `
> False; phone: dark page, gradient "f" badge, "Version 1.0.0-dev
> (263182359)", GPUPixel / mars-face-kit / libyuv / stb_image entries open
> with their full text). New **`lib/screens/open_source_licenses.dart`**:
> `openOpenSourceLicenses(context)` pushes Flutter's `LicensePage` inside
> a dark Fly `Theme` (pink/violet colorScheme), `applicationName: 'Fly'`,
> version + build number from `package_info_plus`, `_FlyMark` gradient
> "f" icon, legalese "Fly is built with the open-source software listed
> below. Thank you to all of their authors." Flutter fills the list with
> every Dart package + engine library by itself (a long list is normal);
> `registerNativeLicenses()` (runs once, before the page opens) adds the
> NATIVE code from `gpupixel-release.aar` that Flutter can't know about:
> **GPUPixel** (Apache-2.0), **mars-face-kit** (PixPark, "the license of
> the GPUPixel repository", Apache-2.0), **MNN** (Alibaba, found linked
> inside `libmars-face-kit.so`, Apache-2.0), **libyuv** (BSD-3) and
> **stb_image** (MIT) - texts copied from the GPUPixel repo `ef552bf`.
> **Any future native library (AAR / .so) must be added there too.**
> `settings_screen.dart`: new row "Open-source licenses" / "Software Fly
> is built with" under Copyright & Sounds. No pubspec / main.dart / rules
> / Worker change. Analyze: 4 harmless style infos from the new file
> (`prefer_interpolation_to_compose_strings` x3,
> `prefer_adjacent_string_concatenation`). **Next:** prod APK (5a-5e,
> `--flavor prod`) with the GPUPixel camera + this page, test on A and B._
>
> _**GPUPixel camera + Open-source licenses - prod DONE 15 Nov 2026**
> (confirmed by Ko: "အဆင်ပြေတယ်"): prod APK `Fly-bn263190102.apk` (commit
> `76e0c98`, 227 s, 204.2 MB), 5c NEW `Software Fly is built with` True +
> `start on this phone. Please close it and try again.` True / OLD `Camera
> could not start: ` False, `libmars-face-kit.so` True, apksigner SHA-256
> = Fly upload key `9c8a679b...92e5b7d9`; installed as an **Update** on A
> and B (no uninstall). Real users' Record camera is now the GPUPixel
> camera (beauty baked into the mp4); no Beauty Lab button on prod;
> Settings -> Open-source licenses shows "Version 1.0.0 (263190102)".
> 5a note: right after a build, `Remove-Item build` can fail on locked
> `.dex` files even after killing Java - `Start-Sleep -Seconds 5` first
> (now part of the 5a block used that night). Still open: gpupixel issue
> #253 (mars-face-kit licence) before the Play Store release._
>
> _15-16 Nov 2026 - **Fly Lab started (separate test app, Fly NOT
> changed).** Ko asked for TikTok-style camera effects: many **futuristic
> backgrounds** (incl. the user's own photo / video) and **futuristic
> "outfit" effects on the person's clothes**, plus Face AR stickers; and
> decided (Ko's idea) to build and test every effect OUTSIDE Fly first and
> merge only what works. So: new Flutter project **Fly Lab** - GitHub
> `starlayaungmim32680-spec/fly-lab` (public), PC
> `C:\Users\AUNG\Desktop\fly_lab`, package `com.aungdev.fly_lab`
> (installs next to Fly + Fly Dev, debug-signed, arm64-only builds in
> ~20-150 s, `*.apk` git-ignored). **Its own notes: `LAB_NOTES.md` in that
> repo - read it before Lab work.** Honest limits told to Ko: backgrounds =
> GPU shaders (no licence issues, unlimited); clothes = only a texture /
> light effect on the clothes area (MediaPipe multiclass model, slow: ~71 ms
> GPU / 218 ms CPU on a Pixel 6), NOT a new 3D garment (that needs cloud
> generative AI); no 3D masks. **Lab step 1 WORKS** (FlyLab-bn263200046,
> commit `5979622`): Fly's GPUPixel camera (copied) + MediaPipe Tasks
> `ImageSegmenter` (`selfie_segmenter.tflite`, Apache-2.0) person cut-out +
> background Blur; Ko's V2250: camera 23-25 fps, mask 35-42 ms on the CPU
> (16-18/s). **Lessons for the later Fly merge:** (1) R8 needs keep rules
> for `com.google.mediapipe.**`, `com.google.protobuf.**`,
> `com.google.common.flogger.**` (else "no caller found on the stack for:
> v0.c") and `com.google.common.**`; (2) MediaPipe's **GPU delegate crashes
> natively on the V2250** -> use the CPU delegate; (3) MediaPipe sends
> anonymous usage metrics to Google -> privacy policy. **Next (Lab step
> 3):** futuristic backgrounds (cyber city, warp tunnel, matrix rain,
> hologram grid, galaxy / aurora, liquid chrome) + fix the light halo
> around the hair; then record, outfit effects, Face AR, merge into Fly._
>
> _16 Nov 2026 - **Fly Lab step 3 WORKS** (Fly NOT changed): 6 futuristic
> animated backgrounds as AGSL `RuntimeShader`s (Android 13+; city, warp,
> matrix, grid, aurora, chrome - `LabBackgrounds.kt`) with a neon rim glow
> around the person, and a halo-free Blur (background blurred with the
> person weighted out). Ko's V2250: still 24-25 fps, mask 32-40 ms (CPU).
> Open: thin white fringe / stair-stepped edge on the shader backgrounds.
> Details in fly-lab `LAB_NOTES.md`._
>
> _16 Nov 2026 (~03:00) - **Fly Lab: live camera effects PAUSED, new
> direction = PHOTO / VIDEO EDITOR** (Fly NOT changed). After edge /
> motion / speed / quality passes (no white shadow, ~19 fps, low-light mode,
> Glow beauty - working; last "hair pass" untested) Ko judged live cut-out
> still not TikTok quality (honest limit: free 256x256 model on the CPU).
> Ko's new plan: pick existing photos / videos -> templates with many
> effects (main wish: ONE PHOTO -> a VIDEO) -> mp4 with the effects baked in
> -> post straight to Fly; plus a lite hand editor and "write text ->
> effects" (LLM via the Worker picks from OUR effects; no generative video).
> Fly's own effect designs (not copies of CapCut). Order: 1) engine + 3
> photo templates, 2) cut-out templates, 3) template panel, 4) slideshow +
> music, 5) effects on videos, 6) lite editor, 7) write-text, 8) merge into
> Fly. Built in Fly Lab first; see its `LAB_NOTES.md`._
>
> _16 Nov 2026 evening - **Fly Lab editor step 1 WORKS** (Fly NOT
> changed): one photo -> an 8 s 720x1280 30 fps mp4 with a template baked
> in (Cinematic / Pulse Zoom / Retro Film = GLSL shaders in
> `PhotoTemplates.kt`, the same shader for the live preview and the
> MediaCodec export in `PhotoVideoEngine.kt`), saved to the gallery
> (Movies/FlyLab). Ko's V2250: 240 frames made in 3.0 s, 9.5 MB. Next: step
> 2 = cut-out templates (3D Pop, Future)._
>
> _17 Nov 2026 - **Fly Lab editor step 3 WORKS** (Fly NOT changed,
> `FlyLab-bn263210025.apk`). Step 2 (cut-out templates) was tried and
> DROPPED - Ko: no background removal in the editor (PhotoMatting.kt and
> the 16 MB multiclass model removed). Instead: 13 templates grouped by
> FEELING (Love: Dreamy, Heartbeat; Hype: Pulse Zoom, Flash Beat, Glitch;
> Cinema: Cinematic, Focus In, Golden Hour; Feel: Sad Rain, Memory
> polaroid, Retro Film; Night: Neon Lines, Snow) + the user's own look on
> top of any template (8 Filters with strength, Adjust sliders, Length
> 5/8/10/15 s) - all baked into the mp4. Ko wants MANY more templates,
> CapCut-like variety but neatly organised. See fly-lab `LAB_NOTES.md`._
>
> _17 Nov 2026 (01:10) - **Fly Lab editor step 4 WORKS**
> (`FlyLab-bn263210050.apk`): template LIBRARY - 35 templates, each in ONE
> category (CapCut-style text tabs For You / Love / Beat / Cinema / Feel /
> Night / Fun / Retro), preview cards rendered from the user's own photo
> (channel "thumbs", offscreen FBO). Ko next: many more + COMBINE effects
> (one on top of another)._
>
> _17 Nov 2026 (01:30) - **Fly Lab editor step 5 WORKS**
> (`FlyLab-bn263210118.apk`): COMBINE - a template + up to 3 stackable
> EFFECTS (Sparkle, Hearts, Snow, Rain, Bokeh, Film Dust, Light Rays, Lens
> Flare, Bubbles, Film Strip, Fireworks, Balloons), rendered as a chain of
> GPU passes (offscreen ping-pong textures; only the last pass applies the
> user's look + fade) - live preview and the mp4 (Ko's test: 8 s, 240
> frames, 4.1 MB). 42 templates in 8 categories (new: Spin, Dolly Zoom,
> Aurora, Kaleido, Art = Comic / Pop Art / Sketch / Duotone). Idea for
> later: auto-balance brightness when several bright effects are stacked._
>
> _17 Nov 2026 - **Fly Lab editor step 6 WORKS** (`FlyLab-bn263210141.apk`):
> 33 stackable effects in their own tabs - Sky (Big Moon, Sunrise, Shooting
> Stars, Night Sky, Birds, Clouds, Rainbow), Nature (Falling Leaves, Sakura,
> Butterflies, Fireflies, Dandelion, Bubbles), Weather, Light, Party (Sky
> Lanterns ...), Retro. 75 GPU shaders in all. Ko next (17 Nov evening):
> wants a CapCut-style EDITOR toolbar (Edit, Audio, Text, Effects, Overlay,
> Captions, Filters, Adjust, Stickers, Aspect ratio, Background,
> Templates) - plan proposed in fly-lab `LAB_NOTES.md`._
>
> _17-19 Nov 2026 - **Fly Lab project editor WORKS** (Fly NOT changed;
> fly-lab commits 8759f69 .. 0d23f29): E1 timeline (split, trim,
> duplicate, speed, reorder), 25 new effects x styles + an effects track
> (time + place on the video), E2 Audio (music from the phone, clip
> sound, volume, fades, AAC in export), E3 Text (11 OFL fonts, 5 Myanmar,
> styles, animations, presets), E4 stickers + photo overlay, Window Card.
> All on the phone, no paid cloud. Details: fly-lab `LAB_NOTES.md`._
>
> _19 Nov 2026 - 🧭 **PRODUCT DIRECTION for the editor (Ko):** Fly
> Creative Studio must have its OWN identity. Do not copy CapCut's (or any
> editor's) UI, branding, icons, layouts, templates, animations or
> proprietary designs; other editors are functional references only.
> Goals: easier for beginners, powerful for advanced creators, visually
> unique, fast and reliable, integrated with Fly Social. Roadmap,
> originality checklist and original UX ideas (Feeling Start, Quick /
> Studio, Fly Dock, Beat Magnet, Look recipes + "Use this look" remix,
> Fly safe zones, Myanmar first): fly-lab `STUDIO_ROADMAP.md`. Nothing
> new is built until Ko says go._
>
> _19 Nov 2026 - **Fly Lab Phase 0 design APPROVED + P0.1 WORKS**: "Fly
> Studio Night" premium dark design system (fly-lab `PHASE0_DESIGN.md`,
> refinements R1-R9: gradient only for primary action / playhead /
> selected; labelled dock tools; labelled + coloured tracks; small-screen
> checks). P0.1 = colours + typography only (new `lib/studio/
> studio_tokens.dart`, `studio_theme.dart`; `project_editor.dart` uses the
> tokens). analyze clean, build OK, Ko OK on phone. Backup tag
> `p0.1-before`. Open: an editor hint has Burmese text (English-only
> rule) - fix in a later step. Next: P0.2 (timeline) only after Ko's OK._
>
> _19 Nov 2026 (evening) - **Fly Lab PAUSED**: Ko decided to make the Fly
> app itself the best first and come back to the editor later. P0.2
> ("River" timeline: one shared `TrackBar`, labelled gutter Story /
> Layers / Magic / Sound, 34 lanes, 44 dp trim handles, "+N" fold) was
> built (analyze clean, build OK) but NOT phone-tested - it is saved on
> fly-lab branch **`p0.2-river`** (commit `6f5d631`); fly-lab `main` stays
> on P0.1 (`dfdcf34`, clean). To resume: `git switch p0.2-river`, finish
> the phone test, then merge._
>
> _19 Nov 2026 - **Bottom bar = "Fly Dock"** (Ko's own mockup; confirmed
> by Ko on DEV `FlyDev-bn263231820.apk`, 216.8 s, 204.5 MB; 5c NEW `Start a
> live stream for your followers` True / OLD `Camera could not start: `
> False). Only `main_navigation_screen.dart` changed: the "Sky Horizon"
> curve + neon glow + always-turning `FlyNavIcon` motion are gone
> (`_navFx` controller and `_HorizonPainter` removed; `nav_icons.dart` is
> now used only by `upload_orbit.dart`). New `_buildDock`: a floating dark
> glass capsule (12 dp side margin, 48 high, 4 above the safe area) joined
> with a round collar in the middle (`_DockPainter`: `Path.combine` union
> of the capsule and the circle, dark gradient fill, thin white rim,
> shadow, thin dividers that keep clear of the collar). Tabs: **Home ·
> Chat · [fly] · Profile · More** - every tab shows icon + name; active =
> filled icon, white bold text and a white pill under it that glides
> between tabs (`AnimatedPositioned`). The middle button is Upload, drawn
> as a dark circle with a `_FlyWordmark` ("fly" italic + `_WingPainter`
> three feathers; replace with a PNG if Ko sends the real logo). **More**
> opens a sheet: Go Live (`_startLiveFlow`, unchanged) / Saved /
> Wallet / Settings - Live is no longer a tab. Total bar height still 58
> (collar top .. bottom) so the feed's views row and caption are not
> covered. Chat unread badge, haptics, hide-on-scroll and Back behaviour
> unchanged. Analyze: only the 3 old infos (2 `unnecessary_cast`, 1
> `use_build_context_synchronously`). **Next:** prod APK (5a-5e,
> `--flavor prod`) after Ko's OK._
>
> _19 Nov 2026 - **"Who reacted" - owner only** (confirmed by Ko on DEV
> `FlyDev-bn263231909.apk`, 213.6 s; 5c NEW `Only you can see who reacted`
> True / OLD `Camera could not start: ` False). Only
> `lib/screens/home/home_video_post.dart` changed: on MY video (existing
> `_isMyPost` getter; reposts = the original video's owner) the like count
> under the heart gets a small `>` and opens `_openReactors` ->
> `_PostReactorsSheet` (new class at the end of the file): live stream of
> `posts/{postId}`, reads the existing `reactions` map {uid: type}, chips
> "All N" + one per reaction type with its count, rows = avatar + name
> from `users/{uid}` (displayName, photoUrl; cached per sheet) + the
> reaction emoji, tap a row -> `PublicProfileScreen` (not for "You"),
> note "Only you can see who reacted". The video pauses while the sheet
> is open and resumes after. Everyone else sees only the number (not
> tappable). Like tap / long-press reactions unchanged. No rules / Worker
> change. **Privacy note:** this is app-level only - the `reactions` map
> is still inside the post doc, which any signed-in user can read; true
> privacy would need reactions moved to an owner-readable subcollection
> + rules (not done). Prod: together with the Fly Dock in one later
> release (Ko: "prod later, all at once")._
> _(Privacy note above is FIXED by the next entry - private reactions.)_
>
> _19 Nov 2026 - **Private reactions** (Ko chose the robust way; confirmed
> by Ko on DEV `FlyDev-bn263232052.apk`, 363 s; 5c pair from the last text
> change: `Only you can see who reacted` True / `Camera could not start: `
> False - this change adds no text, the phone test is the proof). Who
> reacted is no longer inside the post doc:
> **`posts/{postId}/reactions/{uid}` = {type, createdAt}** + the post keeps
> only **`reactionCount`** (int). Three parts:
> 1) **`firestore.rules`** (published to BOTH projects 19 Nov, repo copy
> checked equal to live first): new helpers `reactionCountStep(postId)`
> (post update may change ONLY reactionCount, by exactly +1 with my
> reaction doc created in the same batch (`!exists` / `existsAfter`) or -1
> with it deleted), `validReaction()` (keys type+createdAt, type in the 6
> kReactions keys, createdAt == request.time), `countBefore/countAfter`;
> `match /reactions/{reactorId}`: get = me or the post owner, **list = post
> owner only**, create/delete = me + count moves by 1 in the same batch,
> update = me, only `type`. The old `onlyMyReaction()` map write on posts
> is KEPT for now, marked "TRANSITION ONLY" (prod phones still run the old
> app) - remove it at the prod release.
> 2) **Worker `GET /migrate-reactions?token=<SEARCH_ADMIN_TOKEN>`**
> (`handleMigrateReactions`, deployed to BOTH Workers 19 Nov, repo copy
> checked equal first): 15 posts per page, "Next page" link; per post ONE
> commit: a reactions/{uid} doc for every map entry without a doc
> (createdAt = time of the move), reactionCount = map + existing docs,
> `reactions` map deleted. Idempotent (posts without a map are skipped).
> **Run on DEV only so far** (fly-dev-58b29: 22 posts checked, 7 moved, 12
> reactions moved). **NOT run on prod yet.**
> 3) **App** (`home_video_post.dart`, `home_feeds.dart`,
> `home_notification_post.dart`, `home_screen.dart`): `_VideoPostItem`
> takes `reactionCount` (int, default 0) instead of the `reactions` map
> (`_FeedItem.reactionCount`, all list call sites). The item listens to
> its own `reactions/{me}` doc (`_myReactionSub` -> `_myReaction`);
> `_setReaction(type)` writes ONE batch (new: set doc + increment(1); same
> again: delete + increment(-1); other emoji: update type only) and sets
> `_myReaction` at once, so the UI is instant, offline-safe and quick taps
> toggle correctly (a refused commit reverts). Count shown =
> `post.reactionCount` (Orbit Ring too). `_PostReactorsSheet` now streams
> `posts/{id}/reactions` ordered by createdAt desc. Comments / replies /
> stories / live keep their own reactions as before.
> **(DONE 23 Nov 2026 - see the 23 Nov 22:53 entry; (d) skipped on
> purpose, no Play release yet.)** **PROD RELEASE CHECKLIST (do in this order, same day):** (a) build the
> prod APK (5a-5e) with Fly Dock + who-reacted + private reactions + view
> count (20 Nov entry); (b) run
> `https://livekit-token-worker.chakaboycom.workers.dev/migrate-reactions?token=...`
> AND `.../migrate-views?token=...` AND (22 Nov, S1b) `.../migrate-counts?token=...`
> until "All done"; (c) install on A and
> B and test likes + views; (d) raise the force-update minimum
> (`/app-version`) to this build so old apps update; (e) then, in
> `firestore.rules`, remove the "TRANSITION ONLY" `onlyMyReaction()` line
> from the posts update rule AND change `views` read (also "TRANSITION
> ONLY") to `allow get: if isMe(viewerId); allow list: if false;` (since
> 20 Nov 2026 only the Worker's /post-viewers lists views - not even the
> owner may list them directly, so view history privacy is enforced on
> the server) and make views create require the count step
> (`countAfter`-style, like reactions), then publish rules to both
> projects. (22 Nov, S1b) Also in (e): `saves` read -> `allow get: if
> isMe(saverId) || isPostOwner(postId); allow list: if false;`, `shares`
> read the same with sharerId, and saves create / delete, shares create
> and top-level comments create / delete must move the post's count in
> the same batch (countAfter-style checks like reactions). Old app versions write likes into the map (lost after
> migration) and count views by listing them - that is why (d) and (e)
> matter._
>>
> _19 Nov 2026 - **Dock middle button = "Wing F" mark** (confirmed by Ko
> on DEV `FlyDev-bn263232150.apk`, 336 s; 5c pair from the last text
> change, True / False). Ko wanted the middle logo "simple and not like
> other apps"; four ideas were drawn on the design canvas "Fly bottom nav
> - redesign options" (A fly + wing, B Wing F, C FLY bird, D Swift - D
> dropped, too close to a famous bird logo). Picked **B**: one slanted F
> whose two bars are feathers. `main_navigation_screen.dart`: `_FlyWordmark`
> / `_WingPainter` replaced by `_WingFMark(size: 30 * scale)` +
> `_WingFPainter` (vector paths on a 100x100 grid: stem line (34,86)-(46,24)
> width 11 round; top feather and middle feather cubic paths; white). No
> image asset. The **app icon is NOT changed** (still the blue gradient
> "f"); C (FLY bird) is kept as an idea for a later splash / app icon._
>
> _20 Nov 2026 (00:00) - **View count = `post.viewCount`** (part 3a of "who
> viewed"; confirmed by Ko on DEV `FlyDev-bn263232324.apk`, 242 s; 5c pair
> from the last text change True / False; phone: "N views" right, grid
> counts show, a new viewer from phone B = +1, watching again = no +1,
> playback normal). Found while planning "who viewed": every view number
> (caption line + EVERY profile / public profile / search grid tile)
> streamed the WHOLE `posts/{id}/views` list and counted it - cost grows
> with every viewer. Now: 1) `firestore.rules` `viewCountStep(postId)`:
> the post may change ONLY viewCount, +1, with my first views/{me} doc
> created in the same batch (published to BOTH projects); `views` read is
> still `signedIn()`, marked TRANSITION ONLY (old prod apps count by
> listing). 2) Worker **`GET /migrate-views?token=<SEARCH_ADMIN_TOKEN>`**
> (`handleMigrateViews`, both Workers deployed): 15 posts / page, counts
> each post's views docs and sets viewCount, ONE commit per page, safe to
> run again. **Run on DEV only** (22 posts, 65 views). 3) App:
> `_recordView` (home_video_post.dart) = batch set views/{me} + viewCount
> increment(1) on the first view; `_OwnerInfo` gets `viewCount` (from the
> live post doc) instead of its own views stream (home_post_info.dart);
> the grid tiles in profile_screen / public_profile_screen / search_screen
> stream the post doc and show `viewCount`. **Next (3b): "who viewed"**,
> agreed design: opt-in setting OFF by default, mutual (only viewers who
> also turned it on are listed), 16+ only (DOB from signup), last 30
> days, owner-only list enforced by rules (views doc gets a `visible`
> flag; owner may read only visible == true), one line in the Privacy
> Policy. Ko asked about cost + law first: cost small (reads only when
> the owner opens the list); law: personal data -> transparency + opt-out
> (TikTok: off by default, 16+, both sides; LinkedIn: per-user opt-out)._
>
> _20 Nov 2026 (01:00) - **View history = "who viewed my video" (3b)**
> (confirmed by Ko on DEV `FlyDev-bn263240046.apk`, 248 s; 5c NEW `I'm 16
> or older - turn on` True / OLD `Camera could not start: ` False; two
> phones: A turns it on -> "No one to show yet"; B turns it on + watches
> A's video -> B listed on A; B turns it off -> B gone from A's list).
> Opt-in, OFF by default: `users/{uid}.viewHistory` (bool) +
> `viewHistoryChangedAt`, set from **Settings -> View history** (switch,
> `ViewHistorySettingTile`) after a dialog (last 30 days / works both
> ways / turn off any time / 16+ only, button "I'm 16 or older - turn
> on"). Fly does NOT store the date of birth (Privacy Policy), so 16+ is a
> confirmation, not a DOB check. New **`lib/screens/view_history.dart`**:
> `ViewHistory` (myStream / turnOn / turnOff), `ViewHistorySettingTile`,
> `showPostViewersSheet(context, postId)` -> "Viewers" sheet (avatar,
> name, "2h ago", tap -> PublicProfileScreen; blocked people hidden via
> BlockService; needSetting -> "Turn on view history" button; error ->
> "Couldn't load viewers" + Try again). `home_post_info.dart`: on MY
> video the "N views" line gets a `>` and opens the sheet;
> `home_screen.dart` imports it; `settings_screen.dart` shows the switch.
> **Worker `POST /post-viewers {postId}`** (`handlePostViewers`, Firebase
> ID token): caller must own the post AND have viewHistory on (else
> `{needSetting: true}`); runQuery `posts/{id}/views` createdAt >= now-30d
> desc limit 300; batchGet the viewers' users docs and keep only those
> with viewHistory on NOW (turning it off hides you from every list at
> once); never the owner; max 100 -> `{viewers: [{uid, name, photo,
> at}]}`. The app never lists views itself. Privacy Policy (`/privacy`,
> Worker HTML) got a "View history (optional, off by default)" item. No
> rules change now (views read is still the TRANSITION rule; at the prod
> release it becomes get = me, list = false - see the checklist). Worker
> must be deployed to BOTH Workers._
>
> _20 Nov 2026 (23:40) - **Instant Start** (confirmed by Ko on DEV
> `FlyDev-bn263242313.apk`, 317 s; no new UI text, 5c pair from the last
> text change `I'm 16 or older - turn on` True / `Camera could not start: `
> False; phone: open -> close from Recents -> open again = the first video
> plays at once, several times; swiping normal). Ko: opening the app
> showed the first video ~1 s late. Cause: everything ran one after the
> other (Firebase init -> auth -> Home -> feed query -> ONLY THEN the
> first video's HLS load). Also a bug: `claim()` only worked for a
> FINISHED preload - a video shown while its preload was still loading
> started a second download from zero. Fix (4 files): 1)
> `video_preload_cache.dart`: `_pending` is now a Map of futures;
> **`claimWhenReady(url)`** waits for an in-flight preload and takes it;
> `drop(url)`; `evictExcept` also marks in-flight preloads (`_dropped`,
> disposed when they finish); a failed preload's controller is disposed
> (was a leak). New **`LaunchVideo`** class: `remember(url)` saves Home's
> first video (For You tab) in SharedPreferences `launchVideoUrl`;
> `warmUp()` (first line of `main()`, before `Firebase.initializeApp`,
> never awaited) preloads it in parallel with startup; `settle(topUrls)`
> drops it once if newer posts pushed it out of Home's first 3. 2)
> `main.dart`: `LaunchVideo.warmUp()`. 3) `home_screen.dart`: remember +
> settle in the feed build (NOT a preload of item 0 there - that would
> re-download the playing video on every rebuild). 4)
> `home_video_post.dart` `_initializeVideo`: `await claimWhenReady(...)`;
> if the page was disposed meanwhile the controller is handed back with
> `adopt`. Instant only when the first video is still the same as last
> time; a newer post at the top loads as before._
>>
> _21 Nov 2026 (00:30) - **Profile grid = "Window seats" + "Passport
> stamp"** (confirmed by Ko on DEV `FlyDev-bn263250010.apk`, 215 s; 5c NEW
> `Video, watched` True / OLD `Camera could not start: ` False). Ko: the
> profile video grid looked exactly like TikTok's. Three ideas on the
> design canvas "Fly profile video grid - ideas" (A Window seats, B
> Boarding stubs, C Flight log); Ko picked **A** and asked for an original
> "already watched" mark. New **`lib/screens/window_tile.dart`**:
> `FlyWindowTile` (airplane window: navy gradient frame 4 dp, corners =
> 34% of the width, glare on the top of the glass, view count pill at the
> BOTTOM CENTRE from `post.viewCount`, repost badge top centre) and
> `WatchedVideos` (ValueNotifier set of watched post ids for this app run;
> `check(postId)` = one get of my own `posts/{id}/views/{me}` doc, once per
> post per run; `mark(postId)` is called by the feed's `_recordView`, so a
> profile shows it at once after watching; cleared when another account
> signs in). Watched (other people's videos only) = **gold frame + a
> round tilted "passport stamp" with a plane** at the top-right corner.
> The tile classes `_VideoThumbnail` (profile_screen, public_profile_screen)
> and `_SearchVideoThumbnail` (search_screen) now just return
> `FlyWindowTile` (own profile: showWatched false; public profile: false
> on my own videos; search: true). Grids: spacing 12, padding 12, aspect
> 0.66 (was 2 / 2 / 0.7). Unused `_fmtCount` / `_fmtViews`, the old
> cached_network_image / media_utils / cloud_firestore imports removed
> where they became unused. `home_screen.dart` imports `WatchedVideos`
> for the feed part file. No rules change (my own view doc is readable:
> TRANSITION rule now, `get: isMe` after the prod release)._
>>
> _21 Nov 2026 - **Home header = "Your sky" + calm stories row**
> (confirmed by Ko on DEV `FlyDev-bn263250125.apk`, 220 s; 5c NEW `Your
> story flies here` True / OLD `Camera could not start: ` False - the old
> text had a plane emoji, so it was stored UTF-16 and never matched). Ko:
> the drawn city / landscape behind the stories (DayScene) "looks like a
> cartoon". Ideas on the design canvas "Fly Home stories bar - ideas"
> (story layouts A glass strip / B previews / C floating; backgrounds A
> "Your sky" sunrise/day/night, B aurora, C contrail); Ko picked **A
> (Your sky)**. New **`lib/screens/live_sky.dart`** `LiveSkyGlow`: no
> drawings - a 4-stop sky gradient + a RADIAL GLOW for the sun / moon
> (light only, no disc) + faint fixed stars at night (`_StarDust`),
> blended between key times by the phone's local clock (night 0-5.3,
> sunrise ~6.6, day 8.5-16.3, sunset ~18.1, night from 19.6-21), checked
> every 5 min; a ShaderMask fades the bottom 30% into black so it melts
> into the video. `home_screen.dart`: the whole header (SafeArea: tabs,
> search, bell, StoriesBar, LiveBadgeBar + 6 dp) is a Stack on
> `LiveSkyGlow` from the very top of the screen. `story_screen.dart`
> StoriesBar: `DayScene` removed (and the dev long-press "next day");
> `_FlightPathPainter` (curved dashed route + plane) and its always-running
> `_flow` controller removed; stops in ONE straight row
> (`_stopCenter(i) = (48 + i * 80, 44)`); segmented rings, drift, moods,
> seen order unchanged; empty text "Your story flies here\nfor 24 hours"
> (no emoji); unused `dart:ui` import removed. `day_scene.dart` is no
> longer used anywhere (kept in the repo for now). Profile Sky Pass is
> unchanged._
>
> _21 Nov 2026 (night) - **"Fly Mix": For You is mixed, not newest-first**
> (confirmed by Ko on DEV `FlyDev-bn263252206.apk`, 310 s; no new UI text,
> 5c NEW `Your story flies here` True / OLD `Camera could not start: `
> False). Ko: the last uploaded video was ALWAYS first when the app opened
> and "the videos don't go round". New **`lib/screens/feed_mix.dart`**
> `FeedMix.score({key, ageHours, reactions, views, watched, pinned})` =
> pinned 100 + unwatched 3 + freshness `2.2*exp(-age/36h)` + `0.6*ln(1+
> reactions) + 0.3*ln(1+views)` + `1.4*jitter` (jitter seeded once per app
> run, so each start gives a new order); `spreadCreators` keeps the same
> creator from showing twice in a row (looks up to 6 ahead).
> `home_screen.dart` `_mixed(items)` + `_mixOrder`: the order is decided
> ONCE per run (likes / new view counts never re-sort = no jumping); posts
> that arrive later are added at the END, except MY OWN post younger than
> 15 min, which goes to the top (so I see my upload). On the first ranking
> the video that Instant Start already warmed (`LaunchVideo.warmedUrl`,
> new getter in `video_preload_cache.dart`) is pinned first so it still
> plays at once; `LaunchVideo.remember()` now stores the first UNWATCHED
> video after index 0 (so the next start opens on a different one).
> **Following stays newest-first** (no mix). `home_feeds.dart`
> `_FeedItem.viewCount` (post `viewCount`, reposts 0). `window_tile.dart`
> `WatchedVideos` is now SAVED on the phone (SharedPreferences key
> `watched_<uid>`, newest 800, saved 2 s after a change; `warmUp()` called
> in `main.dart` right after `Firebase.initializeApp`). Still a phone-side
> mix of the newest `kHomeFeedLimit` (100) Everyone posts - with few
> videos the unwatched ones run out fast, then watched ones are mixed in.
> No rules / Worker change. Cost + "millions of users": see To-do "Scale
> plan 2"._
>
> _22 Nov 2026 (00:20) - **Scale plan 2 step S1: feeds load in pages, not
> live** (confirmed by Ko on DEV `FlyDev-bn263252342.apk`, 232 s; 5c NEW
> `Could not load videos.` True / OLD `Camera could not start: ` False; all
> 9 phone tests OK: fast start + Fly Mix, paging past 30, pull-to-refresh,
> live like count, Following, profile/search -> video, delete, new upload
> first, airplane mode). Why: Home listened with `.snapshots()` to the
> newest 100 posts + 100 reposts, so EVERY like / view / comment-count change
> on any of them cost one read on EVERY open phone. New
> **`lib/screens/feed_pager.dart`** `FeedPager(query, pageSize, startAfter)`:
> `refresh()` (first page again), `loadMore()` (startAfterDocument of the
> last doc), `docs` / `loaded` ValueNotifiers, `error`, `hasMore`,
> `isLoading`; a generation counter drops answers of an older refresh.
> **`home_screen.dart`**: consts `kFeedPostsPage = 30` (enough for Fly
> Mix), `kFeedRepostsPage = 10`, `kFeedLoadMoreAhead = 5`;
> `kHomeFeedLimit` (100) is still used by the screens that still listen
> live. `_posts` / `_reposts` FeedPagers (same queries + index as before);
> the build is an `AnimatedBuilder` on `Listenable.merge([_circle.docs,
> _posts.docs, _reposts.docs, _posts.loaded, _reposts.loaded,
> homeDeletedPosts])` and waits for BOTH first pages (so the first mix
> ranks posts and reposts together). `onPageChanged`: index >= slots.length
> - 5 -> `_loadMore()`. `_maybeAutoLoad`: fewer than 10 visible (Following,
> blocked) -> another page on its own, max 4 (`_autoPages`, reset on
> refresh / tab change). **Pull-to-refresh** = `RefreshIndicator`
> (notificationPredicate depth 0) around the PageView -> `_refresh()`:
> both pagers refresh, `_mixOrder` cleared (new Fly Mix), reported list
> re-read, jump to 0; `_firstMix` makes the Instant Start video pinned
> only on the FIRST mix of the run. First page failed + nothing to show ->
> "Could not load videos.\nCheck your connection." + "Try again". My circle
> (`circle_posts.dart`: my own posts + friends' private ones) is still
> live, so my new upload still appears at once (Fly Mix puts my <15 min
> post first). New top-level **`homeDeletedPosts`** (ValueNotifier<Set>):
> `_VideoPostItem._confirmDeleteMyPost` adds the id; Home filters posts and
> reposts (`originalPostId`) by it. **`home_video_post.dart`**: when the
> post doc stream says the doc is gone FROM THE SERVER (`!exists &&
> !metadata.isFromCache`) -> pause + "This video is no longer available".
> Live numbers still come from the one video on screen (its own post doc
> stream). **`home_feeds.dart` SingleVideoScreen** (profile / search /
> sounds / notifications -> a video): reads the tapped post once, page 0 =
> the tapped video (built from the screen's values at once, effects from
> the doc when it arrives, same key = player kept), then a FeedPager of
> Everyone posts `startAfter` the tapped doc (older ones), more near the
> end; swiping UP to newer posts is gone (it used to be the newest 100,
> and a video older than those showed alone). Not changed (still live,
> small or unused): `ShortsScreen` (not opened anywhere), the profile /
> user video lists, comments' video list (`home_post_info.dart`). Still
> live per video and worth a later step (S1b): `_postSubStream`
> ('comments' / 'shares' / 'saves') downloads the WHOLE subcollection to
> count it - needs count fields like viewCount. No rules / Worker change._
>
> _22 Nov 2026 (01:45) - **Scale plan 2 step S1b: comment / share / save
> COUNTS on the post** (confirmed by Ko on DEV `FlyDev-bn263260113.apk`,
> 248 s; no new UI text, 5c `Could not load videos.` True / `Camera could
> not start: ` False; DEV `/migrate-counts` "All done": 22 posts, 18
> comments, 0 shares, 0 saves; phone: new comment +1, reply no change,
> delete comment -1, save -> 1 + in Saved). Why: each video on screen
> streamed its WHOLE comments, shares and saves subcollections only to show
> 3 numbers (`_postSubStream`, removed). **`firestore.rules`**: new
> `saveCountStep` (+-1 with MY saves/{me} created / deleted in the same
> batch), `shareCountStep` (+1 with MY first shares/{me}), `commentCountStep`
> (changedKeys only `commentCount` + `lastCommentId`; +1 when that comment
> is created / -1 when deleted in the same batch); posts update allows them
> for anyone who can see the post. The subcollection rules are NOT
> tightened yet (old prod apps still write without counts) - see the PROD
> RELEASE CHECKLIST (e). **Worker**: `GET /migrate-counts?token=
> SEARCH_ADMIN_TOKEN` (10 posts per page, Firestore `count()` aggregation
> per subcollection = no docs downloaded, one commit per page, Next page
> links, safe to re-run); the admin "Remove" decision on a TOP-LEVEL
> comment also does commentCount -1 in a separate best-effort commit
> (precondition post exists). Report-HIDE does not change counts.
> **App**: `home_video_post.dart` reads `commentCount` / `shareCount` /
> `saveCount` from the post doc it already streams (`Builder` instead of
> the 5 StreamBuilders); "did I save it" = listener on MY saves/{me} doc
> only (`_mySaveSub`, `_mySaved`, set at once on tap, put back on error);
> `_toggleSave` batch adds saveCount +-1; `_shareVideo` writes the shares
> doc + shareCount +1 only the FIRST time (get first). `home_comments.dart`
> `_sendComment`: batch = comment + (top-level only) post `commentCount`
> +1 / `lastCommentId`; `_confirmDelete`: batch delete + (if
> `ref.parent.id == 'comments'`) -1; `_visibleCommentCount` removed.
> **Behaviour change (Ko told):** comments the owner HID are now counted
> (simpler, never drifts); replies are still not counted. Comment
> notifications / moderation unchanged. Rules + Worker deployed on DEV
> (fly-dev rules 22 Nov 00:46, fly-dev-worker 22 Nov); prod rules + prod
> Worker: publish / deploy the same files (safe for old prod apps - only
> new allowances), prod migration only at the prod release. **23 Nov: Ko
> published the S1b rules on aung-1756e and deployed the S1b Worker on
> livekit-token-worker** (both projects equal again)._
>
> _23 Nov 2026 (21:38) - **Scale plan 2 step S4 (app part): "data saver"
> on mobile data** (confirmed by Ko on DEV `FlyDev-bn263272124.apk`, 221
> s; 5c NEW `fly_hls` True / OLD `Camera could not start: ` False; mobile
> data: 10 videos play WITH sound, stories play; Wi-Fi unchanged). Why:
> Bunny bills every byte served (only the part downloaded) and the player
> picked 720p even on mobile data; 2 neighbours + the previous video were
> preloaded; story bar prefetched whole ORIGINAL files (up to 6 people x 3,
> 60 MB each). Bunny master `playlist.m3u8` (checked 23 Nov): AUDIO is its
> own track `#EXT-X-MEDIA TYPE=AUDIO ... URI="audio/audio.m3u8"`, video
> variants `360p/video.m3u8` (~1.2 Mbps), `480p/video.m3u8` (~1.7 Mbps),
> `720p/video.m3u8` (~2.7 Mbps) - so **playing `480p/video.m3u8` directly
> has NO SOUND** (first try, rejected). **`lib/network_service.dart`**:
> `isOnMobileData` (connectivity has mobile and no wifi / ethernet;
> `checkConnectivity()` at init + every change); new `dispose()` (also
> clears 2 old unused_field warnings). NEW **`lib/screens/data_saver_hls.dart`**
> `DataSaverHls`: on mobile data `fileFor(url)` fetches the master
> playlist once (6 s timeout), `cappedMaster()` drops `#EXT-X-STREAM-INF`
> variants whose SHORTER side > 480 (portrait-safe) and
> `#EXT-X-I-FRAME-STREAM-INF`, makes every link absolute (variants +
> `URI="..."` of `#EXT-X-MEDIA`), writes `<temp>/fly_hls/<guid>.m3u8`;
> `controllerFor(url)` = `VideoPlayerController.file(capped)` or the normal
> `networkUrl(playableVideoUrl(url))`; null (Wi-Fi, not Bunny, fetch failed,
> nothing <= 480p, fresh upload not encoded) -> normal url; `isCapped()` /
> `markFailed()` - a capped file that fails to play -> `_VideoPostItem`
> retries at once with the normal url (that video, this run). Used by
> `VideoPreloadCache.preload` and `_initializeVideo` (not for the Early-Play
> `original` file). **`video_preload_cache.dart`**: `preload(url, {extra})`
> - `extra: true` (the one after next, the previous one, initial index 2)
> is skipped on mobile data; call sites marked in `home_screen.dart` and
> `home_feeds.dart` (FullScreen, Shorts, UserVideoFeed, SingleVideoScreen).
> **`story_file_prefetch.dart`**: `prefetch()` returns on mobile data
> (stories stream instead; `StoryVideoPrefetch` warm-up unchanged).
> `media_utils.dart` unchanged (the first 480p-url try was reverted). Not
> done yet (Bunny dashboard, Ko): monthly bandwidth limit on both Stream
> pull zones as a safety cap; Volume tier only after checking its PoPs
> near Malaysia / Myanmar. No rules / Worker change._
>
> _23 Nov 2026 (22:53) - **PROD RELEASE of everything since 19 Nov**
> (confirmed by Ko on phones A and B): Fly Dock + Wing F, who-reacted,
> private reactions, viewCount, View history, Instant Start, Window seats
> + passport stamp, Your sky, Fly Mix, S1 paging, S1b counts, S4 data
> saver. (a) `Fly-bn263272151.apk` (`--flavor prod`, 212 s; 5c `fly_hls`
> True / `Camera could not start: ` False), installed as an Update on A
> and B. (b) prod Worker migrations, all "All done", project aung-1756e:
> `/migrate-reactions` 63 posts checked, 40 moved, 64 reactions;
> `/migrate-views` 63 posts, 211 views; `/migrate-counts` 63 posts, 18
> comments, 5 shares, 7 saves. (c) A/B test OK (likes kept + +-1,
> who-reacted, views, comments, saves, Dock / sky / windows, Fly Mix,
> pull-to-refresh, View history). **(d) force update SKIPPED on
> purpose:** there is no Play release, so `MIN_APP_BUILD` would send old
> apps to a Play page that has no Fly = locked out; prod Worker still has
> no MIN / LATEST variables. Anyone else on an old prod APK must get
> `Fly-bn263272151.apk` by hand (old apps can no longer like / comment /
> count views after (e)). (e) **`firestore.rules` tightened and
> published on BOTH projects:** posts update no longer has the TRANSITION
> `onlyMyReaction()` line (the function stays for comment / reply
> reactions); new helpers `postNumBefore` / `postNumAfter(postId, field)`;
> `views`: get only me, list false, create needs viewCount +1 in the same
> batch; `saves` / `shares`: get me or the post owner, list false, create
> needs saveCount / shareCount +1; top-level `comments` create needs
> commentCount +1 and delete -1 (replies unchanged). **STILL OPEN:**
> `saves` delete is still just `isMe` - `saved_videos_screen.dart`
> "Remove" deletes `posts/{id}/saves/{me}` + `users/{me}/saved/{id}`
> WITHOUT saveCount -1 (bug since S1b: the count stays 1 too high). Fix
> the app (post update -1 in the batch; if the post is gone, delete the
> two docs alone), ship it, then require `postNumAfter(postId,
> 'saveCount') == postNumBefore(...) - 1 || !exists(post)` on saves
> delete. **Bunny (23 Nov):** balance $7.80, auto-recharge OFF, no card ->
> the most Bunny can ever charge is the balance, so no bandwidth limit is
> needed now; at $0 Bunny stops serving = videos stop -> top up below ~$2.
> Before real users: auto-recharge + a monthly bandwidth limit on both
> Stream pull zones (a limit hit DISABLES the zone until next month, so
> set it well above normal use)._
>
> _23 Nov 2026 (23:44) - **Saved screen "Remove" fix (app part)**
> (confirmed by Ko on DEV `FlyDev-bn263272312.apk`, 237 s; analyze "No
> issues found"; 5c NEW `remove this video from Saved. Please try again.`
> True / OLD `remove it right now. Please try again.` False; phone A:
> save +1 -> Saved -> long-press Remove -> tile gone, count -1).
> **`saved_videos_screen.dart`**: `_confirmUnsave` now calls new
> `_removeFromSaved(postId, myId)` -> (1) ONE batch = delete
> `posts/{id}/saves/{me}` + delete `users/{me}/saved/{id}` + post
> `saveCount` increment(-1) (same as `_toggleSave`, rules
> `saveCountStep`); (2) on `permission-denied` / `not-found` (post deleted
> meanwhile): delete the two docs alone; (3) refused again (old data, my
> saves doc missing): delete only `users/{me}/saved/{id}`. Snackbar text
> changed to "Couldn't remove this video from Saved. Please try again."
> No rules / Worker change yet. **STILL OPEN (in this order):** (a) prod
> APK with this fix on A and B (and anyone else on prod); (b) tighten
> `firestore.rules` saves delete on BOTH projects to `isMe(saverId) &&
> (!exists(post) || postNumAfter(postId, 'saveCount') ==
> postNumBefore(postId, 'saveCount') - 1)`; (c) re-run prod
> `/migrate-counts` (safe to re-run) so counts left too high by the old
> Remove are exact again. **All three DONE 24 Nov 00:45 - next entry.**_
>
> _24 Nov 2026 (00:45) - **Saved "Remove" fix on PROD + saves delete rule
> tightened** (confirmed by Ko on phones A and B). (a) `Fly-bn263272357.apk`
> (`--flavor prod`, 243 s; 5a needed one `Start-Sleep 5` retry because
> `.dex` files were still held after killing Java; 5c NEW `remove this
> video from Saved. Please try again.` True / OLD `remove it right now.
> Please try again.` False), installed as an Update on A and B; save +1,
> un-save -1, Saved -> Remove -> tile gone, count -1 (also recorded on
> DEV). (b) **`firestore.rules`** `posts/{postId}/saves/{saverId}`:
> `allow delete: if isMe(saverId) && (!exists(posts/{postId}) ||
> postNumAfter(postId, 'saveCount') == postNumBefore(postId, 'saveCount')
> - 1)` - live rules were first checked equal to the repo copy (`git diff
> --ignore-cr-at-eol --stat` empty), then published on fly-dev-58b29 AND
> aung-1756e. Old apps that un-save without the count are now refused
> (only A / B use prod; anyone else needs `Fly-bn263272357.apk` by hand).
> (c) prod `/migrate-counts` re-run, "All done": aung-1756e, 65 posts, 19
> comments, 5 shares, 7 saves. No Worker change._
>
> _24 Nov 2026 (01:06) - **Bunny dashboard check (S4 dashboard part,
> nothing changed).** Prod Stream library `fly-videos` (756617), "Usage
> this month": 54 videos, bandwidth 4 GB, storage 1 GB; balance $7.72.
> Stream -> fly-videos -> **Delivery**: the library is ALREADY on the
> **High Volume Tier** (from $0.005/GB; still selected after an F5, so it
> is the saved setting - the orange Confirm button is always shown, do
> NOT press it without a reason). Videos played fine on A and B in
> Malaysia on this tier, so it stays. That Delivery page has only tier +
> routing filters (EEA / EU only - leave OFF, Fly is global); **no monthly
> bandwidth limit there**, and Stream pull zones are hidden from Delivery
> -> CDN (that list shows only the Storage zone `fly-images-aungdev756617`,
> 129 MB, $0). **Decision (Ko):** no card on Bunny for now - the balance is
> the spending cap, so no bandwidth limit is needed; top up below ~$2.
> Before the Play release: card + auto-recharge + a bandwidth limit
> together (ask Bunny support where the Stream pull zone limit is).
> `fly-dev` library tier not checked. Biggest Bunny cost is Premium
> Encoding (~$0.05 per video minute), not bandwidth._
>
> _26 Nov 2026 (23:52) - **Scale plan 2 step S2: For You made on the
> server - DONE on DEV** (confirmed by Ko on A and B with
> `FlyDev-bn263302308.apk`, 382 s; analyze "No issues found"; 5c NEW
> `ServerFeed: refresh failed` True / OLD `ServerFeed: failed (` False).
> Before: every phone read the newest 30 posts + 10 reposts from
> Firestore on every app start (FeedPager, S1). Now:
> **Worker** (`livekit_token_worker.js`, section "For You feed, made on
> the server"): `feedRebuild` runs ONE Firestore runQuery for the newest
> 300 `audience == 'everyone'` posts (same index as the app, field
> projection = only what `_FeedItem` needs) + 100 reposts, drops
> `videoFailed`, scores = the everyone-part of Fly Mix (2.2*exp(-ageH/36)
> + 0.6*ln(1+reactions) + 0.3*ln(1+views)), keeps the best 200 in KV
> (binding **`FEED_KV`**, key `feed:v1`, `{builtAt, scanned, items:[{kind,
> id, createdAtMs, score, data}]}`). Rebuilt by a **Cron Trigger `*/5 * *
> * *`** (`scheduled()`), after `/search-index-post` (new post; unless the
> list is <10 s old), after the Bunny webhook marks a post ready/failed
> (<60 s rule), and on **`POST /feed` with `{fresh: true}`** (app
> pull-to-refresh) if the list is >60 s old - then /feed answers with the
> NEW list directly (KV copies in other locations can be ~60 s behind:
> this was why phone B first did not see A's new video). `/feed` reads KV
> with `cacheTtl: 30`; no KV binding -> 503 (app falls back). Ko's page:
> `GET /feed-rebuild?token=SEARCH_ADMIN_TOKEN` (rebuilds + shows top 15),
> `&view=1` = show the current KV list and its age, no rebuild.
> **App:** new `lib/screens/server_feed.dart` (`ServerFeed`: one POST
> /feed, 10 s timeout / 20 s when fresh; `failed` only if there is no list
> at all - a failed refresh keeps the old list); `home_feeds.dart`
> `_FeedItem.server(ServerFeedItem)`; `home_screen.dart`: For You =
> server list + my circle's live posts (the circle copy wins on
> duplicates, so my own upload shows at once); the S1 `FeedPager`s now load
> ONLY for the Following tab or when the server list failed
> (`_startPagers`), no paging in server mode (whole list at once);
> pull-to-refresh = `_server.refresh(fresh: true)`. Fly Mix (unwatched
> first, random, spread creators, blocked/reported out) still runs on the
> phone. **DEV setup done:** KV namespace `fly-feed-dev` (Standard
> location), binding `FEED_KV` on fly-dev-worker, Cron `*/5 * * * *`;
> `/feed-rebuild` showed fly-dev-58b29, 23 posts. **Free-plan limits:** KV
> 100k reads / 1,000 writes a day (Cron = 288 writes; fresh rebuilds at
> most 1/min) - move to Workers Paid ($5/mo) when users grow. Firestore
> rules: no change. **STILL OPEN - S2c (prod):** KV namespace `fly-feed`,
> binding `FEED_KV` + Cron `*/5 * * * *` on `livekit-token-worker`, deploy
> this Worker (live-vs-repo check first), `/feed-rebuild` on aung-1756e,
> then prod APK on A and B. Until then the prod app (old) is unaffected,
> and a new prod app without the prod KV falls back to the Firestore pages
> (/feed -> 404/503)._
>
> _28 Nov 2026 (00:35) - **S2c: server-made For You on PROD - DONE**
> (confirmed by Ko on A and B). Prod Worker `livekit-token-worker` was
> first checked equal to `aa467e8` (`git diff --ignore-cr-at-eol --stat
> aa467e8 -- cloudflare/livekit_token_worker.js` empty, then `git checkout`
> back to the S2 file). Prod setup: KV namespace **`fly-feed`** (Standard),
> binding `FEED_KV` -> `fly-feed` on livekit-token-worker, Cron `*/5 * * *
> *` (the Schedule tab first showed "30" minutes - use the Cron expression
> tab; the Trigger page then needs **Save** on "Unsaved changes"). Worker
> deployed; `/feed-rebuild` = aung-1756e, 62 posts + 2 reposts scanned.
> `Fly-bn263312303.apk` (`--flavor prod`, 221 s; 5c NEW `ServerFeed:
> refresh failed` True / OLD `ServerFeed: failed (` False) on A and B.
> **Bug found on prod and fixed in the Worker only:** the first For You
> video showed "Couldn't load - tap to retry" - the list ranks liked
> videos high, and prod's most-liked videos are the OLD Cloudinary ones
> (June-Oct), which cannot play (Cloudinary account disabled); before S2
> the feed was newest-first, so they sat at the bottom. DEV has only Bunny
> videos, so it never showed there. Fix: `FEED_DEAD_VIDEO_HOSTS =
> ['res.cloudinary.com']` + `feedVideoPlayable()` - posts and reposts with
> such a videoUrl are left out of the list (remove if Cloudinary is ever
> reactivated). After it: 27 posts, 0 reposts in the list (both prod
> reposts were Cloudinary videos). Deployed on livekit-token-worker AND
> fly-dev-worker. Test: A posts -> B pull-to-refresh at the first video ->
> the new video is at the top. (Profile / Following still show the old
> Cloudinary videos that cannot play - old problem, not S2.)_
>
> _1 Dec 2026 (13:30) - **"Never show a video I already watched" (W1 + W2
> + W3) - DONE on DEV** (confirmed by Ko on A and B with
> `FlyDev-bn263351306.apk`; analyze "No issues found"; 5c NEW `check for
> new ones` True / OLD `Pull down on the first video later` False).
> Ko's choices: (1) **option (b)** - once watched, a video NEVER comes
> back in For You (no rewatch section); after the last unwatched video
> comes the **"You're all caught up ✨"** page (`_CaughtUpEnd` in
> `home_feeds.dart`; an extra last PageView page, `endPages`); (2)
> "watched" = **3 s of playing** (or to the end of a shorter video) -
> `home_video_post.dart` `_onVideoProgress` -> `WatchedVideos.mark`
> (`_markedWatched`); no longer marked in `_recordView` (that runs as
> soon as the item is built); (3) **my own videos are left out** of my
> For You (only my fresh upload, first). **W1 (app):**
> `home_screen.dart` `_mixed` leaves out `hidden(i)` = watched or my own
> (not own-fresh), decided when the mix is made / an item arrives, so the
> playing video never vanishes; an EMPTY For You still shows the normal
> header (tabs / search / stories) with only the caught-up page below
> (first version hid the header - Ko could not switch to Following;
> fixed: the "Nothing here yet" text is now only for the Following tab);
> pull-down on the caught-up page = `_refresh`. **W2 (Worker + app):**
> the KV list keeps up to 1,000 (`FEED_POSTS_SCAN` 1000,
> `FEED_REPOSTS_SCAN` 300, `FEED_MAX_ITEMS` 1000), `/feed` answers pages
> of `FEED_PAGE_SIZE` 200 (`{page}` -> `{page, hasMore}`);
> `server_feed.dart` `loadMore()` (30 s back-off after a failure);
> `_maybeLoadMoreServer` asks for the next page when fewer than 15
> unwatched videos are left (`_unwatchedLeft`). Cost: a rebuild reads at
> most 1,300 docs once per 5 min for everyone (~$0.17/day with 1,000+
> posts). **W3 (Worker + app):** D1 table **`seen`** (uid, post_id, at;
> PK uid+post_id) in the search D1 (`SEARCH_DB` - fly-search /
> fly-search-dev), created by `ensureSearchSchema`; `POST /seen-add {ids}`
> (max 100, INSERT OR IGNORE, keeps newest 5,000 per account, pruned on
> ~2% of calls) and `POST /seen-list` (newest 5,000). `window_tile.dart`
> `WatchedVideos`: keeps newest **5,000** ids on the phone (was 800),
> queues new ones and sends them every 20 s / 20 ids, and fetches
> `/seen-list` at most once a day (`watched_pull_<uid>`) - so a reinstall
> / another phone knows them. Checked in D1 console (fly-search-dev):
> `SELECT uid, COUNT(*) AS n FROM seen GROUP BY uid;` -> 2 rows (A, B).
> Free-plan cost: 1 D1 row written per watched video (100k rows/day
> free). Not done: `seen` rows are not deleted when an account is
> deleted; ids watched before this version are not uploaded. **Deployed:**
> fly-dev-worker and **livekit-token-worker (prod)** (prod live code was
> first checked equal to `cec92a0`; `/feed-rebuild` after deploy:
> aung-1756e, 64 posts + 2 reposts scanned, 29 in the list). The OLD prod
> app (`Fly-bn263312303`) keeps working with it (page 0 only). **STILL
> OPEN: prod APK** with this code on A and B._
>
> _1 Dec 2026 (14:00) - **"Never show a watched video again" on PROD -
> DONE** (confirmed by Ko on A and B). `Fly-bn263351335.apk` (`--flavor
> prod`, 329 s; 5a: the first Remove-Item hit locked `.dex` files, the
> second one after 5 s worked; 5c `check for new ones` True, `seen-add
> failed` True, `Pull down on the first video later` False), installed
> as an Update on A and B. D1 console on **fly-search** (prod): `SELECT
> uid, COUNT(*) AS n FROM seen GROUP BY uid;` -> 2 rows (A and B), so
> the `seen` table was created by the Worker and sync works. Prod For You
> has only ~29 playable videos, so A and B soon reach the "You're all
> caught up" page - expected (option (b))._
>
> _1 Dec 2026 (15:03) - **Old Cloudinary videos hidden everywhere - DONE**
> (confirmed by Ko on DEV and PROD, A and B). The Cloudinary account is
> disabled, so every `res.cloudinary.com` video showed "Couldn't load".
> Ko chose option (a): hide them for **everyone, the owner too**, and
> **do not delete** any Firestore data (a later clean-up / re-upload is
> still possible). Code: `video_upload_service.dart` has
> `kDeadVideoHosts = ['res.cloudinary.com']` and `isDeadVideoUrl(url)`;
> `isVideoVisibleTo()` now returns false for a dead URL first, so every
> screen that already used it (home feed pagers, Following, public
> profile posts) drops them. Extra filters with `isDeadVideoUrl`: home
> pager reposts (`home_screen.dart`), Shorts reposts
> (`home/home_feeds.dart`), own Profile posts + reposts
> (`profile_screen.dart`, also 3 `withOpacity` -> `withValues(alpha:)`),
> public profile reposts (`public_profile_screen.dart`). The Worker
> already skips them in the For You list (`FEED_DEAD_VIDEO_HOSTS`, 28 Nov).
> Profile post counts now count only playable videos. Builds:
> `FlyDev-bn263351424.apk` (no change seen on DEV - it has no Cloudinary
> videos, no regressions) and `Fly-bn263351446.apk` (`--flavor prod`,
> 222.7 s, 5a clean first try; no new text so no 5c pair - checked on
> the phones: no dead tiles on own / other profiles, tiles open the
> right video, For You + Following fine). No Worker or rules change.
> **Next:** delete the D1 `seen` rows when an account is deleted._
>
> _1 Dec 2026 (20:25) - **Delete account also deletes my watched list
> (D1 `seen`) + account-switch fix - DONE** (confirmed by Ko on DEV and
> PROD with throw-away accounts, D1 console before/after).
> (1) First try (Worker only): `/search-sync-me` got `DELETE FROM seen
> WHERE uid = ?1` in its "account deleted" batch - it did NOT work on its
> own (the row stayed), because it only runs when `users/{uid}` is
> already gone, and ids still waiting for the 20 s push timer could be
> sent AFTER the clean-up. Kept as an extra safety net.
> (2) The real fix: new Worker route **`POST /seen-clear`**
> (`handleSeenClear`) - deletes all of the CALLER's `seen` rows, no other
> checks. App: `WatchedVideos.forgetForDeletedAccount()`
> (`window_tile.dart`) stops the push timer, clears `_pending`, waits for
> a send already on its way, calls `/seen-clear`, then removes
> `watched_<uid>` / `watched_pull_<uid>` from SharedPreferences.
> `profile_screen.dart` Delete account calls it right after
> `_deleteMyBunnyMedia()` (token still valid). 5c string:
> `seen-clear failed`.
> (3) Bug found while testing: after Sign out -> sign in / sign up on the
> SAME app run, Home still used the OLD account's watched list (it only
> switched when a video was marked), so a brand-new account saw "You're
> all caught up" at once. Fix: `WatchedVideos.warmUp()` now also listens
> to `FirebaseAuth.authStateChanges()` and switches the list at once
> (listener added before runApp, so it runs before Home rebuilds).
> Builds: DEV `FlyDev-bn263351611.apk` (344.8 s, 5c True), PROD
> `Fly-bn263351703.apk` (339.8 s, 5c True). Tests: DEV `fly-search-dev`
> 3 rows -> 2 after Delete account (`0CqE5KPx...` gone); PROD
> `fly-search` 3 rows -> 2 (`vRkPzdgY...`, 21 rows, gone). The old
> leftover row of the first DEV test was deleted by hand (`DELETE FROM
> seen WHERE uid LIKE 'fecrXsMJ1xbo%'` - tip: use LIKE with the start of
> a uid read from a photo, 0/O and 1/l are easy to mix up). Both Workers
> (`fly-dev-worker`, `livekit-token-worker`) deployed with this code.
> Not covered: the public `/delete-account` web form (Ko deletes those
> by hand - also run `DELETE FROM seen WHERE uid = '<uid>'` in D1 then)._
>
> _1 Dec 2026 (23:28) - **S3 hot counters for VIEWS - DONE** (DEV and
> PROD, confirmed by Ko: views appear, `view_pending` empties). Problem:
> every view was a batch "my views doc + posts.viewCount +1" - one
> Firestore doc takes only ~1 write/s, so a viral post would fail.
> Now: (1) the app writes ONLY `posts/{id}/views/{me}` (View history +
> passport stamp; `home_video_post.dart` `_recordView`). (2) A view is
> counted when I have watched 3 s: the ids already go to `/seen-add`
> (W3); every row that is really NEW in D1 `seen` = +1 in the new D1
> table **`view_pending(post_id, n)`** (created by ensureSearchSchema).
> (3) `flushViewCounts(env)` TAKES the rows atomically (`DELETE ...
> RETURNING`, so two runs never count twice), writes them with ONE
> Firestore `:batchWrite` of `viewCount += n` transforms (up to 400,
> `currentDocument.exists`, each write on its own; NOT_FOUND = post
> deleted, dropped), and puts the amounts back if Firestore fails. It
> runs from the Cron Trigger (now FIRST, before the For You rebuild - the
> first version ran them side by side and the flush never happened,
> probably the rebuild used up the free-plan CPU), from `/seen-add` at
> most once a minute per Worker copy (`viewFlushSoon`), and from Ko's
> check page **`GET /view-flush?token=SEARCH_ADMIN_TOKEN`** (shows
> `{flushed, dropped, retry}` or `{error}`). (4) `firestore.rules`:
> `viewCountStep` removed - no app can change viewCount any more; views
> doc create = `isMe && canSeePostId`. Published on fly-dev and
> aung-1756e. Notes: a view now needs 3 s of watching (was: as soon as
> the video was built); numbers can lag up to ~1-5 min; a person whose
> `seen` row was pruned (5,000 kept) can count once more on a re-watch;
> people who viewed before 28 Nov (no `seen` row) count once more -
> both tiny. Do NOT run the old migrate-counts for viewCount (it would
> reset it to the number of views docs). Builds: DEV
> `FlyDev-bn263352100.apk` (211.3 s), PROD `Fly-bn263352244.apk`
> (315.5 s); no new text, so no 5c pair. Cron `*/5 * * * *` checked on
> fly-dev-worker. Reactions (reactionCount) are still +1 per tap in a
> batch - make them S3b the same way only if they ever get hot._
>
> _2 Dec 2026 (00:18) - **Bug 2: post owner could change counts /
> owner / video - FIXED** (rules only, no APK; confirmed by Ko on DEV and
> PROD: upload, own like/unlike, save/remove, comment add/delete, others'
> like/save/share all OK). Before: the owner branch of posts `update` had
> no field limits, so the owner could write any `viewCount` /
> `reactionCount` / ... (cheating For You's popular score - the 1 Dec
> "no app can change viewCount" was NOT true for the owner), change
> `userId` (post shows as someone else's), swap `videoUrl` /
> `bunnyVideoId` after the Worker's video re-check, and `create` could
> start with big counts. Now: new helper **`postCountFields()`**
> (viewCount, reactionCount, commentCount, saveCount, shareCount,
> lastCommentId); posts `create` may not contain them; the owner branch
> of `update` may not change them, may not change `userId`, and may not
> change `videoUrl` / `bunnyVideoId` once `videoReady` is true (missing
> = true). The owner's own like / save / comment still work through the
> `*CountStep` lines; `syncVideoReady` (videoReady only) still works.
> Live-vs-repo check (§7 step 2) done first on both projects - identical.
> Not covered: the owner can still re-`set` `createdAt` (bump a post to
> "fresh") - small, later if needed._
>
> _2 Dec 2026 (03:44) - **B1 step 1 (app): no more emails - DONE on DEV**
> (confirmed by Ko, `FlyDev-bn263360319.apk`, 355.6 s; 5c `ensureUserDoc
> try` True / `Could not send the report. Please try again.` False; new
> account after Sign out -> Sign up = `flyer965143`, doc has displayName,
> tzOffsetMin 480, fcmToken, termsVersion, NO email). PROD not yet.
> Changes: (1) `main.dart` `_ensureUserDoc` no longer writes `email`; a
> new account's name is **`flyer` + 6 random digits** (was the email's
> first part - anyone could almost guess the email); written with
> `merge: true` also when the doc exists but has no displayName.
> (2) `post_upload_manager.dart` no `userEmail` on new posts;
> `home_video_post.dart` reposts no longer copy `userEmail`.
> (3) Never shown any more: `home_post_info.dart` OwnerInfo fallback
> (old posts still carry userEmail) = "Fly user"; live host / comment /
> story / share / sound-credit fallbacks = "Fly user" (not the email's
> first part); live viewer LiveKit participant name = "Viewer".
> (4) `profile_screen.dart`: Edit profile Save no longer writes `email`;
> own profile fallback "Fly user"; Edit profile gets the SAVED name only
> (the placeholder was saved as a real name once).
> **Two old bugs found while testing (since 21 Oct):** (a) Sign up writes
> the Terms fields first, so the doc already existed and `_ensureUserDoc`
> skipped the name - new accounts had NO displayName (e.g. DEV
> `ZhvOmu...`, Oct 21); (b) Settings -> Sign out uses pushAndRemoveUntil
> (LoginScreen), which REMOVES AuthGate, so a Sign up after Sign out
> never ran `_ensureUserDoc` / `registerAndSaveToken` until a full app
> restart = no name, no tzOffsetMin and **no fcmToken (no call / chat
> pushes)**. Fix: `AuthGate.ensureUserDoc` is static, deduped per uid,
> waits for `getIdToken()` and retries 4x (2/4/6/8 s); `main()` calls new
> `_watchSignIns()` after runApp - an `authStateChanges` listener that
> runs ensureUserDoc + registerAndSaveToken for EVERY sign-in. Old
> nameless accounts get a flyer name the next time they open the app.
> Test leftovers on DEV (delete by hand): `n4M9...` ("Fly user" saved),
> `k4KJ8...`, `0tws2...` (`au43cggguo`), `1jRWlg...` (`flyer965143`).
> Seen while testing (new, open): the same phone's `fcmToken` is on two
> accounts after a switch (Sign out does not clear it) -> pushes for the
> old account still reach this phone = B10 in the To-do list.
> **B1 still open:** step 2 Worker (drop `userEmail` from
> `FEED_POST_FIELDS` / `FEED_REPOST_FIELDS` - /feed sends every post's
> email to every phone; migration removing `email` from users and
> `userEmail` from posts / reposts, and giving nameless users a flyer
> name), step 3 rules (refuse `email` / `userEmail`) after the PROD APK._
>
> _2 Dec 2026 (14:14) - **B1 step 2 (Worker): DONE on DEV only.** Live
> check first (fly-dev-worker = repo, no diff). Changes in
> `cloudflare/livekit_token_worker.js`: (1) `'userEmail'` removed from
> `FEED_POST_FIELDS` and `FEED_REPOST_FIELDS` - /feed had sent every post
> owner's email to every phone; (2) new one-time page **`GET
> /migrate-emails?token=SEARCH_ADMIN_TOKEN`** (`handleMigrateEmails`,
> `MIGRATE_EMAIL_STEPS`): users -> posts -> reposts, 100 docs a page, one
> commit a page, "Next page" links; deletes `email` (users) /
> `userEmail` (posts, reposts); a user doc with no displayName gets
> `flyer######` (also upserted into D1 search via
> `searchUserStatement`); safe to run twice; Firebase Auth's sign-in
> address untouched. Ko on DEV: deployed fly-dev-worker, /feed-rebuild
> OK (29 items), /migrate-emails -> "All done" (reposts page: 1 checked,
> 0 - that repost was made with the new APK); Firestore checked:
> `0tws2...` no email field, `ZhvOmu...` (Oct 21, nameless) now
> `flyer135958`, old post `zFrpPT1C6uQ2iYEMLtcU` no userEmail. **PROD
> still to do (Ko: later), in this order:** live-check
> `livekit-token-worker` -> deploy it (stops the /feed leak at once; the
> old app shows a blank owner name only while the profile loads) -> PROD
> APK (B1 step 1) -> `/migrate-emails` on the prod Worker (only AFTER the
> PROD APK - the old app keeps writing them) -> B1 step 3 rules._
>
> _2 Dec 2026 (15:28) - **B4 + B3 (views) FIXED on DEV** (app only, no
> Worker / rules; `FlyDev-bn263361439.apk`, 238.8 s; 5c `seen_pending_`
> True / `Could not send the report. Please try again.` False). PROD not
> yet (goes with the next PROD APK). **B4:** `home_video_post.dart` -
> `_recordView()` (my `posts/{id}/views/{me}` doc) no longer runs in
> initState (= as soon as the item was built, also preloaded neighbours /
> a 1 s swipe past); it now runs right after `WatchedVideos.mark()` in
> `_onVideoProgress` (3 s played). Before, a profile tile's
> `WatchedVideos.check()` found that doc and marked the video = +1 view,
> passport stamp and hidden from For You for a video never watched. Also
> saves one Firestore read per video shown. Ko's test: swiped past B's new
> video in <1 s -> no gold frame on B's profile, no view (the one
> `flushed: 1` was the uploader's own view - after posting the app opens
> the new video). **B3:** `window_tile.dart` `WatchedVideos` - `_pending`
> (ids waiting for /seen-add) is saved on the phone at once
> (SharedPreferences `seen_pending_<uid>`, `_savePending()` on add /
> send / trim), sent the moment the app goes to the background (new
> `_SeenFlushOnPause` WidgetsBindingObserver -> `flushNow()`, registered in
> `warmUp()`), and re-sent 3 s after the next start if still unsent
> (`_load`); Delete account removes the key too. An account switch keeps
> the old account's unsent ids on disk for its next sign-in (/seen-add
> ignores a repeat, no double count). Ko's test: watched ~5 s, swiped Fly
> Dev away at once -> /view-flush `flushed: 1` (before the fix: 0 for
> good)._
>
> _2 Dec 2026 (16:22) - **B5 (fake views via /seen-add) FIXED on DEV**
> (Worker only, no APK; fly-dev-worker; PROD Worker later with the B1
> PROD steps). `handleSeenAdd` still saves every `seen` row (For You
> hiding unchanged) but a NEW row counts as a view only while the
> account's views today (UTC) are under **`VIEW_DAILY_CAP` = 500** - new
> D1 table **`view_quota (uid, day, n)`** (in `ensureSearchSchema`),
> upsert ... RETURNING n; rows older than 2 days dropped now and then
> (1%). Optional Worker variable `VIEW_DAILY_CAP` overrides 500 (for
> tests). If the quota step fails the views still count (fail-open - the
> `seen` rows are already saved, a retry could never count them).
> Response now `{ok, added, views}`. Ids that are not a post were already
> dropped at flush (`currentDocument exists`). Not covered: views of
> private posts still count (D1 `posts` only holds Everyone posts, so it
> can't be used as the check); fresh accounts each get 500/day. Ko's test
> with variable `VIEW_DAILY_CAP=1`: both new videos got no view - D1
> console showed `view_quota` for `1jRW...` = 8 (6 videos watched earlier
> after the deploy had already used the 1), `seen` rows saved at 08:09
> UTC, `view_pending` empty = the cap works. **Remember:** the test
> variable must be deleted on fly-dev-worker (Ko did it with the final
> deploy). D1 console (Cloudflare -> D1 -> fly-search-dev -> Console) is
> the quickest way to check these tables._
>
> _2 Dec 2026 (16:47) - **B6 (/upload-video had no limit) FIXED on DEV**
> (Worker only, no APK; fly-dev-worker; PROD Worker later with the other
> PROD steps). `handleUploadVideo(request, env, caller)`: before a Bunny
> slot is made, `videoUploadsLast24h` counts the caller's rows in the new
> D1 table **`video_uploads (video_id PK, uid, at)`** (+ index uid, at;
> in `ensureSearchSchema`); at **`VIDEO_UPLOAD_DAILY_CAP` = 30** in any
> 24 h -> `429 {error: 'upload_limit', limit}` (no Bunny cost). A
> finished upload is recorded with `recordVideoUpload`. Fail-open if D1
> is missing / fails. Optional Worker variable `VIDEO_UPLOAD_DAILY_CAP`
> overrides 30. `/delete-my-media` now also deletes every video in
> `video_uploads` for the caller (uploads that never became a post) and
> removes those rows once no videos are left. Posts and stories share the
> cap. Ko's test with the variable = 1: first upload OK (row
> `jYtU...` / `2eb84e45-...`), second -> app showed `Upload failed (429):
> {"error":"upload_limit","limit":1}` with Retry. (The test variable
> was NOT deleted that day - Ko hit `limit:1` again on 3 Dec 00:32 and
> deleted it then; fly-dev-worker now uses the default 30.) The raw text
> was replaced by a friendly line on 3 Dec 2026 (01:52 entry, B12 APK). **Later (next APK, small):** `video_upload_service.dart` shows
> that raw text - map 429 `upload_limit` to a friendly line ("You've
> posted a lot today - try again tomorrow") like `posting_banned`._
>
> _2 Dec 2026 (20:58) - **B10 (push token stayed on the old account after
> Sign out) FIXED on DEV** (app only; `FlyDev-bn263362011.apk`, 354.8 s;
> 5c `forgetPushToken: ` True / `Could not send the report. Please try
> again.` False). PROD with the next PROD APK. New
> `NotificationService.forgetPushTokenBeforeSignOut()` in
> `notification_service.dart`: (1) gets this phone's token; if my users
> doc's `fcmToken` equals it, `update({'fcmToken': FieldValue.delete()})`
> (never erases a token another phone saved later); (2)
> `FirebaseMessaging.deleteToken()` so any copy left anywhere stops
> working; the next sign-in gets a fresh token (registerAndSaveToken via
> `_watchSignIns`). Each step has a 3-4 s timeout, never throws. Called
> right before every `FirebaseAuth.signOut()`: `settings_screen.dart`
> (Log out), `terms_consent.dart` (`_logOut`), `account_closed.dart`
> (`_signOut`), `new_password_screen.dart` (signing out another account
> before signing in). Also: `registerAndSaveToken` now adds the
> `onTokenRefresh` listener only once (`_tokenRefreshSub`; it ran on every
> sign-in). Ko's test on DEV: `ko min` (`jYtU...`) doc had `fcmToken:
> "e4QyDbbxRG-..."` -> Settings -> Log out -> the doc has no `fcmToken`
> (displayName is followed by hasSeenOnboarding). Seen: `isOnline` stays
> true for up to the 60 s staleness window after Log out (presence
> heartbeat) - small, left as is._
>
> _2 Dec 2026 (21:56) - **B8 (notification spam) FIXED on DEV**
> (`firestore.rules` only, no APK; published on fly-dev-58b29 only -
> **aung-1756e still has the old rule**, publish it with the other PROD
> steps; safe for the old PROD app, it writes the same kinds/fields).
> `users/{uid}/notifications` create now also needs: `uid != me`,
> `!blockedBetween(uid, me)`, `type in ['reaction', 'comment', 'reply',
> 'comment_reaction', 'message', 'follow', 'friend_request',
> 'friend_accept']` (**'moderation' only from the Worker** - a fake
> "your account will be deleted" notice was possible before), only the
> app's fields (`type, text, fromId, fromName, fromPhoto, seen,
> createdAt, postId, replyKind, commentId, commentText, isReply,
> targetId`), `seen == false`, `text` / `commentText` strings <= 4000,
> `fromName` <= 80. All 10 app places that create notifications were
> checked against it (friend_service `_notify`, public_profile /
> home_post_info follow, chat `_notifyOther`, story reply, home_comments
> comment / reply / comment_reaction, home_video_post
> `_createNotification`). Ko's DEV test: like, comment, chat message and
> reply notifications all still arrive. Note: `blockedBetween` = 2 extra
> reads per notification create._
>
> _2 Dec 2026 (22:59) - **B7 (Delete account left half-done on a network
> drop) FIXED on DEV** (app only, `profile_screen.dart`;
> `FlyDev-bn263362221.apk`, 208.2 s; 5c `isn't fully deleted yet` True /
> `Could not send the report. Please try again.` False). PROD with the
> next PROD APK. `_confirmDeleteAccount` after the password check now:
> (1) reads my posts once and HIDES them first (`audience: 'only_me'`,
> batched) and deletes my reposts (batched) + my liveStreams doc - before
> any Bunny file is deleted; (2) `_deleteMyBunnyMedia` (still before the
> post / story docs go - the Worker reads them); (3) posts and stories
> deleted with the new static helper `_batchedWrites` (400 writes per
> commit) instead of one await per doc; (4) every step can run again; a
> non-auth failure shows "Your account isn't fully deleted yet - check
> your connection and tap Delete account again to finish." (8 s) instead
> of the raw error. Ko's test with a test account (1 video + 1 repost):
> back to Login; users doc, the post and the repost all gone. Ko then saw
> B11 (other people's reposts of the deleted video)._
>
> _3 Dec 2026 (01:05) - **B11 (repost of a gone video showed an empty,
> unplayable video) FIXED on DEV** (`FlyDev-bn263362350.apk`, 344.6 s;
> 5c `The account that posted it was deleted.` True / `Could not send
> the report. Please try again.` False; `firestore.rules` published on
> fly-dev-58b29, Worker deployed on fly-dev-worker). PROD (rules on
> aung-1756e + prod Worker + APK) with the other PROD steps.
> **App** (`home_video_post.dart`): the post-doc StreamBuilder now treats
> "doc gone (not from cache)" and `permission-denied` as gone and shows
> the new `_GoneVideoNote` instead of the player: "<name> shared this" +
> note, a card "This video isn't available" + icon + the REASON, and on
> MY repost a "Remove from my profile" button (deletes
> `reposts/{me}_{postId}`). The reason comes from 2 one-time reads (8 s
> timeout): `postStatus/{postId}` (`removed` -> "It was removed for
> breaking Fly's Community Guidelines.", `hidden` -> "It's hidden while
> Fly reviews reports about it."), else `users/{ownerId}` (missing ->
> "The account that posted it was deleted.", `accountClosed` -> "...was
> closed for breaking Fly's Community Guidelines.", post deleted ->
> "<name> deleted it.", not allowed -> "<name> changed who can see it.").
> All text English (Ko: Fly is a worldwide app). **Rules:** new
> `match /postStatus/{postId}` read if signedIn, write false (Worker
> only). **Worker:** `modRemoveBunnyVideo` and admin Remove (post) write
> `postStatus {state:'removed', at}`; report-hide writes `{state:
> 'hidden'}`; admin Restore deletes `postStatus/{postId}`. Ko's tests
> (owner flyer965143 / mim mom): account deleted, Only me (set in the
> Console - see B12), owner deleted the video, and Remove from my profile
> - all OK. removed / hidden not tested on a phone (admin page only).
> Note: the profile grid tile of a gone repost still shows the copied
> thumbnail (the reason shows on tap) - small, optional later._
>
> _3 Dec 2026 (01:52) - **B12 (couldn't change who can watch a video
> after posting) FIXED on DEV** (app only, no rules / Worker change;
> `FlyDev-bn263370122.apk`, 223.2 s; 5c `Couldn't change who can watch.
> Check your connection and try again.` True / `Could not send the
> report. Please try again.` False). PROD with the next PROD APK.
> `home_video_post.dart` `_showMyPostSheet`: the "Who can watch: <label>"
> row is now shown for EVERY audience (was: only non-Everyone, info only)
> with a "Change" trailing text; not shown while under review (the rules
> refuse an audience change on a hidden / limited post). Tap ->
> `_changeMyPostAudience` -> `showAudiencePicker` (post_audience.dart, the
> same sheet as the Post screen) -> `posts/{id}.update({audience})` (15 s
> timeout) -> SnackBar "Who can watch: <emoji> <label>" and
> `SearchService.indexPost` (Worker `/search-index-post` re-reads the post:
> Everyone = indexed, any other audience = removed from Search). For You
> follows at the next rebuild (~5 min). Others' reposts of a now-private
> video show B11's "<name> changed who can see it.". `home_screen.dart`
> imports `../search_service.dart` (show SearchService).
> `video_upload_service.dart`: 429 `upload_limit` -> "You've reached
> today's upload limit. Please try again tomorrow." with
> `isPostingBan: true` (so posts and stories show it without Retry, like
> a posting pause). Ko's test (2 phones): Everyone -> Only me -> the
> other phone can't watch it; back to Everyone -> watchable again. OK._
>
> _3 Dec 2026 (03:12) - **PROD release of the 2 Dec bug hunt - DONE**
> (B1, B3, B4, B5, B6, B7, B8, B10, B11, B12 + the sign-up fixes; B2 was
> already on prod). In this order: (1) **prod Worker** live check
> (`livekit-token-worker` = commit `81a4069`, no diff) -> deployed the
> current Worker (B1 /feed without userEmail + /migrate-emails, B5 view
> cap, B6 upload cap, B11 postStatus); `/feed-rebuild` on aung-1756e OK
> (67 posts scanned, 32 in the list). (2) **PROD APK
> `Fly-bn263370225.apk`** (230.0 s; 5c `Couldn't change who can watch...`
> True, `The account that posted it was deleted.` True, `Your account
> isn't fully deleted yet` True, `Could not send the report. Please try
> again.` False); Ko installed it on the prod phones and tested: app
> opens, For You, upload, ••• Who can watch, like / comment
> notifications - OK. (3) **`/migrate-emails` on the prod Worker** ->
> "All done" (users, posts, reposts; last page reposts: 2 checked, 2
> emails removed). (4) **Rules**: live check of aung-1756e (= commit
> `5d47723`, no diff), then the new `firestore.rules` published on
> fly-dev-58b29 AND aung-1756e (both projects equal again). New in it,
> **B1 step 3**: `users` create / update refuse an `email` key; `posts`
> create and the owner's update refuse `userEmail`; `reposts` create /
> update refuse `userEmail` (+ B8 notifications and B11 postStatus, now
> on prod too). Ko's test after publishing (upload, edit name, repost,
> like / comment notifications) - OK. Old app builds (before
> `Fly-bn263370225`) now fail when they write an email - every prod phone
> must have this APK or newer._
>
> _4 Dec 2026 (00:05) - **Live safety L5 (banned / closed accounts could
> still go live) FIXED on DEV** (`FlyDev-bn263372116.apk`, 311.0 s; no 5c
> pair - the new text comes from the Worker; `firestore.rules` published
> on fly-dev-58b29, Worker deployed on fly-dev-worker). PROD later with
> the other Live safety steps. **Worker** `handleTokenRequest`: for a
> `live_<uid>` room where the caller IS the host, new
> `liveHostRefusal(env, uid)` reads `users/{uid}` + `moderationStrikes/
> {uid}` -> 403 `{error:'account_closed', message}` if `accountClosed`,
> 403 `{error:'live_banned', until, message}` if `postBanUntil` OR the
> NEW field `liveBanUntil` is in the future ("You can't go live right now
> because of a Community Guidelines strike. You can go live again after
> 5 Dec 2026." / forever: "Going live is turned off for your account
> because of Fly's Community Guidelines."), 503 `live_check_failed` on a
> read error (fails CLOSED). Viewers are not checked. **Rules:** new
> `liveBanned()` (postBanUntil or liveBanUntil in the future);
> `liveStreams/{hostId}` create / update with `status == 'live'` refused
> while banned (ending is always allowed). **App** (`live_screen.dart`):
> `_fetchLiveKitConnectionDetails` returns `{'refused': message}` on a
> 403 / 503 with a JSON message; Go Live shows it as the error text; the
> viewer `_join` also checks `details['token'] == null`. `liveBanUntil`
> is written by nobody yet - L2-L4 / L-AI will write it (Worker only;
> moderationStrikes stays Worker-write-only). Ko's test: a
> `moderationStrikes/{uid}` doc with `liveBanUntil` = 5 Dec 12:00 PM ->
> the message above; doc deleted -> live works; a 2nd phone can watch
> it. (First try "didn't work" only because the Console doc was never
> saved.) Seen in the test, to fix next: while the refusal shows, the red
> LIVE badge and the flip-camera button still show; and the ban is
> checked only AFTER the camera / mic permission prompt. Bunny balance 3
> Dec: $6.86 (December so far $0.68 / 3 GB after heavy testing; recharge
> below ~$3)._
>
> _4 Dec 2026 (00:58) - **Live screen fixes FIXED on DEV** (app only,
> `live_screen.dart`; `FlyDev-bn263380035.apk`, 208.7 s; no 5c pair - no
> new unique text, checked by eye: photos next to comments). (1) **Couldn't
> leave a live** (Ko): `LiveInteractionLayer`'s `CoinBalanceBadge` sat at
> top 8 / right 12 - exactly ON the host's and the viewer's X button, so
> X opened Top supporters. Moved to top 60 (under the top bar); the host's
> `_ReactionPulseBar` moved to padding.top + 104; gift banners now sit
> above the comment area (bottom = commentHeight + 90). (2) **"Take-off"
> comments** (Ko: photo + name, comments rise and vanish half-way, unlike
> other apps): new `_LiveCommentStream` (listens to the last 8 comments;
> on join shows the last 4; max 10 on screen; area = 34 % of the screen
> height with a ShaderMask that fades the top ~45 %) + `_TakeOffCommentBubble`
> (avatar 28 px - photo or first letter, name, text; host = purple bubble +
> HOST tag; boards in 0.45 s, lives 9 s, then "takes off" up-right with a
> small tilt and fades). `_sendComment` now also writes `userPhoto` and
> reads my name / photo only once. Replaces the old 150 px ListView.
> (3) From the L5 test: ban checked BEFORE the camera / mic prompt (token
> first, then permissions); LIVE badge and flip button hidden while an
> error / ban message shows. Ko's test on 2 phones: X ends / leaves the
> live, comments with photo + name rise and take off, host HOST bubble,
> gifts / hearts fine - OK. Unique Live ideas offered, not built (Ko to
> pick later): Boarding announcement ("✈️ <name> boarded"), live sky
> background, Live passport stamp after 5 min, "✈️ 23 passengers" +
> altitude bar, Captain's (host's) pinned message._
>
> _4 Dec 2026 (17:40) - **Live safety L-AI FIXED on DEV** (Worker deployed
> on fly-dev-worker; `FlyDev-bn263381334.apk`, 357.8 s; 5c `Your live was
> ended because it broke the Live Guidelines.` True / `Could not send the
> report. Please try again.` False). No rules change. PROD with the other
> Live safety steps (deploy the prod Worker only together with / after the
> PROD APK - see below). **App** (`live_screen.dart`, host): after going
> live, `_startFrameChecks` (first after 3 s, then every 15 s):
> `_checkFrame` = `_localVideoTrack.mediaStreamTrack.captureFrame()` ->
> `ui.instantiateImageCodec(targetWidth: 288)` -> PNG -> base64 ->
> POST `/live-frame` (workerAuthHeaders, 25 s timeout). Answer
> `{warning, message}` -> red banner (12 s) + haptic; `{ended, message}`
> -> `_endedBySafety` (disconnect, show the message). New
> `RoomDisconnectedEvent` listener: if the Worker closed the room and I
> didn't end it -> "Your live has ended.". `_confirmEnd` just leaves when
> nothing is live any more. **Worker:** `handleLiveFrame` (D1
> `live_frames(uid, last_at, flag_at)`, created in ensureSearchSchema)
> runs `modImageVerdict` (OpenAI omni-moderation, free); `nudity` once ->
> warning (flag_at = now); again within 60 s -> `liveEndForSafety`:
> commit `liveStreams/{uid}` {status 'ended', endedBy 'ai', endedReason}
> + `moderationStrikes/{uid}` {liveBanUntil = now + 24 h, liveBanReason
> 'nudity'} + `liveFlags/{uid}_{ms}` {hostId, reason, source 'ai',
> createdAt, state 'open'} (Worker-only collection, for L4), then
> `liveKitDeleteRoom` (Twirp RoomService/DeleteRoom with a roomCreate
> token - `createLiveKitToken` got a `roomCreate` option) -> viewers see
> "This live stream has ended". violence / self-harm only logged; no AI
> answer -> nothing (fail open per frame). Frames are never stored. Cron
> (5 min) `endSilentLives`: a `status == 'live'` stream older than 3 min
> with no frame for 3 min -> ended (endedBy 'system', reason
> 'no_safety_check', no ban) + room deleted - stops a changed app that
> sends no frames, and cleans up crashed lives. **L5 message** for a
> Live-only AI pause (liveBanUntil + liveBanReason 'nudity'): "Going live
> is paused until <day> because Fly's AI found nudity or sexual content in
> your last live." (no "strike" wording). TEST hook kept in code: Worker
> variable `LIVE_AI_TEST_UID` = a uid -> every frame of that account
> counts as nudity (DEV only; Ko added it for the test and DELETED it
> after). Ko's tests: warning after ~3 s, live ended ~15 s later on the
> host, the viewer phone showed "This live stream has ended", Go Live ->
> the new pause message; `liveFlags` + `liveBanUntil` / `liveBanReason`
> written; after cleanup (variable deleted, test docs deleted) a normal
> 1-minute live had NO warning (no false positive on a face / room). Also
> deleted the leftover L5 test doc (`moderationStrikes/0tws2…`).
> **PROD order for Live safety:** PROD APK first (it sends frames), THEN
> the prod Worker - an old app sends no frames and the cron would end its
> lives after 3 min._
>
> _4 Dec 2026 (23:38) - **Live beauty + live video quality FIXED on DEV**
> (app only - Dart + Android native, no rules / Worker change; final APK
> `FlyDev-bn263382307.apk`; no 5c pairs for the later rounds - no new
> unique text, checked on the phones). Ko: "as soon as the live starts the
> face should be smooth and fair, no options; bright even in a dark room;
> the VIEWER must see it clearly". **(1) Beauty in the live video:** new
> `android/app/src/main/kotlin/com/aungdev/fly/LiveBeauty.kt` - a
> flutter_webrtc 1.6.0 frame processor
> (`com.cloudwebrtc.webrtc.video.LocalVideoTrack.ExternalVideoFrameProcessing`,
> added with `FlutterWebRTCPlugin.sharedSingleton.getLocalTrack(id)
> .addProcessor`): VideoFrame -> toI420 -> packed I420 -> GPUPixel
> `GPUPixelSourceRawData` (FRAME_TYPE_YUVI420) -> BEAUTY_FACE_FILTER
> (skin_smoothing, whiteness; no landmarks) -> `GetI420Buffer` ->
> JavaI420Buffer -> new VideoFrame (previous output released on the next
> frame). So host preview, viewers AND the L-AI captureFrame all get it.
> Channel `fly/live_beauty` enable {trackId, smooth, white} / disable,
> registered in MainActivity (`LiveBeautyRegistrar`, step 8).
> `build.gradle.kts`: `implementation("io.github.webrtc-sdk:android:144.7559.09")`
> (flutter_webrtc 1.6.0 has it only as its own implementation - keep the
> version equal when flutter_webrtc is upgraded). Light: average Y of the
> camera frame -> gamma 0.62 (dark) .. 0.9 (bright), smoothed, applied to
> the OUTPUT Y with a 256-byte LUT in Kotlin (NOT another GPUPixel filter -
> see the 13 Nov CONTRAST crash note); skipped when gamma > 0.88 (bright
> room). Speed guard: average ms per beauty frame (EMA); > 40 ms after 90
> frames -> beauty off for that live (logged "too slow on this phone");
> any exception -> beauty off, plain video goes on. Values (live_screen
> .dart): smooth 0.6, white 0.28 (was 0.7 / 0.16 in the 1st try). Dart:
> `_enableBeauty()` after going live and after a camera flip (new track
> id), `_disableBeauty()` on end / safety end / dispose. **(2) Viewers saw
> a soft, choppy picture** (Ko's screenshots: host preview sharp, viewer
> soft = the SENT stream was made smaller): host `Room(roomOptions:)` now
> 720p (`VideoParametersPresets.h720_169`), `VideoPublishOptions(
> videoEncoding: 2.5 Mbps / 30 fps, videoCodec: 'h264' (hardware encoder -
> LiveKit's default VP8 is mostly CPU, which the beauty also needs),
> backupVideoCodec disabled, simulcast: false, degradationPreference:
> balanced)`; viewer `_refreshHostTrack` calls
> `pub.setVideoQuality(VideoQuality.HIGH)`. Ko's final test (host on
> WiFi): clear, smooth, beauty on - OK. If a weak phone still struggles,
> the next step is a GPU-only beauty (camera texture -> GL shader ->
> encoder, no CPU copies)._
>
> _5 Dec 2026 (20:54) - **Live safety L1 FIXED on DEV** (app only -
> `lib/screens/live_screen.dart`, no rules / Worker change; APK
> `FlyDev-bn263392017.apk`; 5c pair "I am 18 or older" / "_liveRulesVersion"
> both True). The first time someone goes live, `_goLive()` (after reading
> my users doc, BEFORE the token / camera) shows `_LiveGuidelinesSheet`
> (bottom sheet, not dismissible): "Before you go live - Fly Live
> Guidelines", 5 rules (no nudity / sexual - AI checks, 24 h pause; no
> violence / hate / bullying; keep children safe; respect privacy; viewers
> can report). "I agree - go live" is off until "I am 18 or older" is
> ticked; "Not now" pops the screen. On agree: `users/{uid}` set merge
> `{liveAgreedAt: serverTimestamp, liveAgreeVersion: 1}` (15 s timeout; a
> failed write still goes live this time and asks again next time). Asked
> again only when `_liveRulesVersion` (GoLiveScreen) is raised. Users may
> write their own doc (rules only block `email` / coins), so no rules
> change. Client-only check (not enforced by the Worker) - fine for now.
> Ko tested: sheet, button off/on, Not now, agree -> live, 2nd time no
> sheet - OK._
>
> _5 Dec 2026 (23:46) - **Live safety L2 + L3 FIXED on DEV**, plus two
> Live fixes (Worker + app; no rules change; final APK built 23:13, 5c
> "Host's connection is weak" / "maxBitrate: 1600" True). **L2 (app):**
> viewer top bar has a ⚑ button (left of X; hidden while connecting /
> ended / error) -> `_LiveReportSheet` "Report this live" with 7 reasons =
> the Worker's REPORT_REASONS keys (sexual, child_safety, violence, hate,
> self_harm, spam, other) -> POST `/live-report {hostId, reason}` ->
> SnackBar "Thanks for reporting..."; the flag turns red; a 2nd tap says
> "You already reported this live". **L3 (Worker):** `handleLiveReport`:
> refuses own live; live not 'live' -> {ok, ended}; writes
> `liveReports/{hostId}_{sessionMs}_{reporter}` (sessionMs = liveStreams
> startedAt; Worker-only collection - no rules match = denied to apps)
> {hostId, reporterId, reason, counted, sessionStartedAt, createdAt,
> status 'pending'}; "counted" like post reports (termsAcceptedAt >=
> REPORT_MIN_ACCOUNT_AGE_HOURS, reporterStanding rejected < 3). Counted
> 'sexual' / 'child_safety' reports go into D1 `live_reports(host_id,
> session_ms, reporter, at)`; >= `LIVE_REPORT_END_AT` (default 3; Text
> variable only for testing) different reporters within 5 min ->
> `liveEndForSafety(env, hostId, 'reported', 'reports')` (room closed,
> liveBanUntil +24 h, liveBanReason 'reported', liveFlags doc).
> `liveHostRefusal` now says "Going live is paused until {day} because
> several viewers reported your last live for breaking the Live
> Guidelines." for 'reported'. Host app: on RoomDisconnectedEvent it
> reads its liveStreams doc; endedBy 'reports' -> "Your live was ended
> because several viewers reported it ... You can go live again in 24
> hours." (also turns the beauty off). Tested with LIVE_REPORT_END_AT=1
> (deleted after) - OK. **Old comments in a new live (Ko):** all lives of
> a host share liveStreams/{hostId}/comments, so `_LiveCommentStream`
> now reads startedAt first and listens with `where('createdAt', >=
> startedAt)` (fallback: last 30 s). **Viewer picture blurry / blocky /
> choppy (Ko: host on 4G, viewer on the HOST's hotspot = one 4G link
> carried upload + download):** host encoding 2.5 Mbps / 30 fps ->
> **1.6 Mbps / 24 fps** (720p H.264 kept); LiveKit
> `ParticipantConnectionQualityUpdatedEvent` -> orange `_WeakNetChip`
> "Weak connection" (host, own link poor/lost) / "Host's connection is
> weak" or "Your connection is weak" (viewer). Test with the viewer on
> its OWN network. Ko tested all - OK._
>
> _6 Dec 2026 (00:30, confirmed 22:15) - **PROD release of all Live work**
> (L5 ban check, L-AI frame checks + silent-live cron, L1 Guidelines + 18+,
> L2 + L3 reports, Live beauty, 1.6 Mbps / 24 fps video + weak-connection
> pill, own-live comments, Live UI fixes) from commit `8f975c8`, in the
> required order: (1) PROD APK `app-prod-release.apk` bn **263392353**
> (5c "Report this live" / "maxBitrate: 1600" True), installed + a live
> tested (Guidelines sheet, live OK); (2) `livekit_token_worker.js` pasted
> + deployed to **livekit-token-worker**, no LIVE_AI_TEST_UID /
> LIVE_REPORT_END_AT variables, cron "Every 5 minutes" present; (3)
> `firestore.rules` (liveBanned) published to **aung-1756e**. Ko checked:
> a PROD live stays on past 3 min (frames reach the Worker), the viewer
> sees ⚑. NOTE: anyone on an OLD prod APK now has lives ended after 3 min
> by the cron (`no_safety_check`) - they must update. In a pitch-dark
> room the picture is black (auto light can only lift a dim room).
> Until L4 exists, Ko reviews `liveReports` / `liveFlags` and edits
> `moderationStrikes` (liveBanUntil / liveBanReason) in the Console._
>
> _6 Dec 2026 (23:47) - **Live AI stricter, on DEV** (Ko: "can the AI
> remove nudity / sexual on Live now?" - mostly, not 100%; asked for
> A + B + C). App (`live_screen.dart`): `_frameEvery` 15 s -> **5 s**,
> first frame check **1 s** after going live (was 3 s). Worker
> (`handleLiveFrame`): now calls `modImageResult` + `modImageVerdictOf`
> itself to see the scores; **severe** = `categories['sexual/minors']`
> or `category_scores.sexual >= LIVE_SEVERE_SEXUAL_SCORE (0.8)` -> ends
> the live AT ONCE (no warning; liveEndForSafety source 'ai_severe').
> 0.4-0.8 still warns first and ends on a 2nd hit within 60 s (now ~5 s
> later). Test hook: `LIVE_AI_TEST_UID` (= nudity) + `LIVE_AI_TEST_SEVERE
> = 1` (= sure). 5c "Duration(seconds: 5)" (-SimpleMatch) /
> "LIVE_SEVERE_SEXUAL_SCORE" True. Ko tested on DEV: severe -> ended at
> once with no warning; non-severe -> red warning then ended ~5 s later;
> after removing the variables + ban, a normal clothed live had no
> warning. Costs: host uploads a ~100 KB frame every 5 s (more data);
> OpenAI moderation free; ~720 D1 writes per live hour. Either release
> order is safe (old app + new Worker = 15 s frames; new app + old
> Worker = 5 s frames, no severe rule)._
>
> _7 Dec 2026 (22:47) - **Live AI stricter RELEASED TO PROD** (commit
> `46c1711`): PROD APK bn **263402358** (5c "Duration(seconds: 5)" True)
> + `livekit_token_worker.js` deployed to livekit-token-worker (no test
> variables). Ko tested a normal PROD live - no warning, OK. No rules
> change._
>
> _8 Dec 2026 (00:11) - **Live safety L4 FIXED on DEV** (Worker only -
> `livekit_token_worker.js`; no APK, no rules). Admin page `/admin` has a
> new chip **📡 Live** (count filled quietly after login; ↻ reloads the
> Live list while that chip is on). `POST /admin-api` new actions:
> `lives` (`adminLiveQueue`: liveFlags state 'open' + liveReports status
> 'pending', grouped per host; + users / moderationStrikes / liveStreams
> in one batchGet; sorted live-now, severe (ai_severe or a child_safety
> report), newest; 60 shown) and `live-decide {hostId, decision,
> minorConfirmed}` (`adminLiveDecide`): dismiss / lift (dismiss + delete
> liveBanUntil + liveBanReason, "Good news" note) / end (live only, no
> ban) / ban1 / ban7 / ban_forever (liveBanUntil +1 d / +7 d /
> BAN_FOREVER_MS, liveBanReason 'admin', note) / close (child safety
> only, needs the minor tick: accountBanned + closeAccountForGood).
> Anything but dismiss / lift ends a live that is on (liveStreams
> endedBy 'admin' + LiveKit DeleteRoom), marks the host's open liveFlags
> 'actioned' and pending liveReports 'accepted' (counted reporters
> accepted +1; dismiss / lift = 'dismissed' / 'rejected', rejected +1),
> and writes moderationActions/live~{host}~{ms}. Notes go to
> users/{host}/notifications/mod~live~{ms} (type moderation, action
> live_banned / restored). `liveHostRefusal` new text for liveBanReason
> 'admin': "Going live is turned off until {day} after a review by the
> Fly team." The card shows every open AI / reports stop with its time,
> report reasons, Live-now / Severe / Live-off badges and the buttons
> (Lift ban only while a ban is on). Ko tested on DEV: the card
> (6 AI stops + 1 reports stop), Live off 1 day -> card gone, host got
> the note and the "after a review by the Fly team" message. Lift ban
> not tried on a phone yet (the ban had been deleted in the Console
> first). Limitation: a host only shows up while something is open -
> to undo an admin ban with nothing open, delete liveBanUntil /
> liveBanReason in the Console._
>
> _8 Dec 2026 (00:29) - **Server AI check for pictures on `/upload-image`,
> on DEV** (Worker only; no APK, no rules). After the Bunny Storage PUT,
> files ending .jpg / .jpeg / .png / .webp (profile photos, story images,
> chat photos - NOT voice notes) are checked with `modImageResult` on
> `https://{BUNNY_IMAGES_CDN_HOSTNAME or
> fly-images-aungdev756617.b-cdn.net}/{fileName}` (OpenAI downloads it -
> no base64 in the Worker, free-plan CPU) + `modImageVerdictOf`. Refused
> (nudity / violence / self_harm) -> DELETE the file from Bunny Storage +
> 422 `{error: 'image_refused', reason, message}`; no AI answer -> kept
> (fail open). Test hook `UPLOAD_IMAGE_TEST_UID` (that uid's pictures are
> refused). Ko tested on DEV: a normal photo uploads; with the test
> variable the profile photo save failed with image_refused. The app
> shows the raw text ("Save failed: Exception: Image upload failed:
> {...}") - normal apps check pictures before upload, so only a changed
> app hits it; a friendly app message can come later. Note: a refused
> file may stay in the CDN cache for a while, but nobody gets its URL._
>
>
> _Last checked against the code: 27 Sep 2026 (commit `5955a16`) — fixed
> the nav-bar description, package list and feature list, and added Sky
> Note, Fly Memories, Reaction Pulse, Timeline Highlights, the 13+ age gate
> and back-button behavior, which were built but missing from this file._

> 🧭 **New chat with Ko? Read §2 (who Ko is, how he likes to work) and
> §7 (the exact step-by-step loop every task follows) before anything
> else.** Ko asked (2 Oct 2026) that every new chat works exactly the way
> the long Sep–Oct 2026 sessions did - §7 is that recipe.

> ℹ️ **This file is long (~1,400 lines).** Some web-fetch tools return only a
> short summary or a stale cached copy of it. If what you got has no
> "Bunny Stream" section or no To-do list near the end, you did **not** get
> the real file — fetch it again (or clone the repo) before relying on it.

> ⚠️ **Keep deployed code and the repo in sync (Ko's standing rule).**
> Two things run outside the Flutter app and are deployed **by hand**:
> the **Cloudflare Worker** (repo copy: `cloudflare/livekit_token_worker.js`)
> and the **Firestore security rules** (repo copy: `firestore.rules`).
> Every time either one is changed and Deployed (Cloudflare) or Published
> (Firebase Console), the **same file must also be committed and pushed**
> to this repo in the same session. Otherwise the repo copy silently drifts
> from what's actually live, and the next assistant will edit an outdated
> version. As the assistant: after giving Ko a new Worker or rules file,
> always finish with the `git add` / `commit` / `push` steps for it, and
> before editing either file, ask Ko to confirm the repo copy still matches
> what's live.

---

## 1. What the app is

**Fly** is a TikTok / Facebook-style short-video **social + chat app** built in
**Flutter**. It has a full-screen vertical video feed, Stories, chat (text /
image / voice / video call), profiles, follow, reactions, comments, live
streaming, gifting, a cute animated mascot guide, online presence, and more.

- **GitHub repo:** https://github.com/starlayaungmim32680-spec/aung
- **Default branch:** `main`
- **Raw file URL pattern (fetch current code from here):**
  `https://raw.githubusercontent.com/starlayaungmim32680-spec/aung/main/<path>`
  - Example: `https://raw.githubusercontent.com/starlayaungmim32680-spec/aung/main/lib/screens/home_screen.dart`
- **Android package name:** `com.aungdev.fly` (this was renamed at some point
  from the Flutter default `com.example.fly` — always confirm the current
  value from `android/app/src/main/kotlin/<package-path>/MainActivity.kt`'s
  directory path or `android/app/build.gradle.kts`'s `namespace`/`applicationId`
  rather than assuming).

---

## 2. Owner & working style (please follow)

- The owner is **Ko** and communicates in **Burmese**. Please reply in Burmese.
  Ko addresses the assistant as "ဆရာ" (teacher); call him "Ko". Keep the tone
  warm and encouraging (he signs off with 🥰 - a 🥰 back is fine), short
  paragraphs, simple words, bold for the key point. He often types fast with
  typos - read for meaning, don't correct him.
- When Ko asks **"ဘယ်လို အလုပ်လုပ်တာလဲ" (how does it work?)** about a planned
  feature, explain it BEFORE coding: what happens today, what will change,
  a small arrow flow (`A sends → Worker → FCM → B's phone`), an everyday
  analogy if it helps (post office / postman / address), edge cases, which
  files change, and whether rules/Worker change. Then ask "လုပ်မလား Ko?".
  If he already said "let's do it", explain briefly and deliver the code in
  the same reply.
- For UI, Ko's standing request is \*\*"like Facebook/TikTok, but not identical
  - cooler and prettier than them"\*\* (ပိုမိုက် ပိုလန်း). Add a Fly touch:
    Fly gradient (#FF4B6E → #9C4DFF → #3A8DFF), glass/blur banners, small
    spring/scale animations, haptics, friendly empty/error states - and say
    in the reply exactly what is "extra" compared to Facebook.
- **Always provide a FULL file rewrite** (the entire file, top to bottom), never
  a diff or partial snippet.
- **All code comments and strings must be in English** (only chat replies are in
  Burmese).
- Ko develops on **Windows + VS Code**, and tests by building a release APK and
  side-loading it on an Android phone (`flutter build apk --release
--flavor prod`, or `--flavor dev` for the Fly Dev test app - since
  5 Oct 2026, see §3). Ko also
  sometimes runs `flutter run` for quicker debug-mode iteration. Ko has no
  physical/emulated device or Flutter SDK on the assistant's own side — always
  hand Ko the exact commands (`flutter pub get`, `flutter analyze` first, then
  `flutter build apk --release`) and wait for his pasted terminal output before
  claiming anything works.
- Ko builds **one feature at a time** and tests before moving on. Prefer small,
  isolated, verifiable steps — especially for anything touching layout,
  navigation, video playback, calls, or native Android (Kotlin/Manifest) code.
  A recent case study in why: a video-upload migration (see §3, Bunny Stream)
  went through three different upload mechanisms before landing on one that
  actually worked, because each intermediate approach _looked_ correct but
  failed in a way only visible after Ko tested on a real device.
- After a change is confirmed working, Ko asks to commit and push. Give him the
  exact `git add` (naming the specific changed files, not `git add .`),
  `git status` (to confirm), `git commit -m "..."`, and `git push` commands,
  one block at a time, and wait for his pasted terminal output before
  continuing. If `flutter pub get` caused `pubspec.lock` to also show as
  modified, tell him to add and commit that too (a separate small commit is
  fine if he already pushed without it).
- When adding a new pubspec dependency, mention the risk of a transitive
  version conflict (e.g. a package pinned to an old major version of `http` or
  similar) and have Ko run `flutter pub get` before writing any code against
  it — this has come up multiple times (connectivity_plus vs livekit_client,
  tus_client vs the app's http ^1.2.2).
- Ko likes a **playful, colorful, mascot-driven UI** (see "Flyla" the bird
  mascot, gradient logos, sparkle animations) and cares about small UX details
  (confirmation dialogs before destructive actions, friendly error messages
  instead of raw error text, cute reactions instead of plain state changes).
  Default to this style for new UI unless told otherwise.
- **Fly is a global (worldwide) app.** Every user-facing text - in the
  app AND on web pages (e.g. `/delete-account`) - is **English only**. Don't
  add Burmese text or language toggles to the product (Ko asked to remove a
  Myanmar toggle on 3 Oct 2026). Burmese is only for chat replies to Ko.
- Ko is also thinking about a possible logo redesign: a "FLY" wordmark
  stylized as a bird (tail feathers before the F, wings sprouting near the Y,
  a round head+beak+eye after it) — inspired by wordmark-as-object techniques
  (e.g. "BEE" drawn as an actual bee). Not finalized into app-icon assets yet.
- When walking Ko through a web dashboard (Cloudflare, Bunny, Firebase
  Console), give **click-by-click steps** and have him send a screenshot
  when unsure. Before any **Delete** button, tell him to read the dialog's
  title first — in Sep 2026 a "Delete secret APP_SHARED_SECRET" dialog
  opened by mistake while he was trying to delete a different variable (it
  was cancelled in time; deleting it would have broken calls, uploads and
  live streaming). Never ask him to paste secrets/tokens into the chat.
- Ko plans to **earn money from the app later** (ads/coins), so treat
  licensing, copyright, security and cost-at-scale as real requirements, not
  nice-to-haves.
- The assistant (Claude) typically has **no Flutter SDK, emulator, or physical
  device** in its own environment — it cannot run `flutter analyze`,
  `flutter build`, or `flutter run` itself. Always give Ko the exact commands
  to run and wait for his results; never claim something was built, tested, or
  verified without him actually running it.

---

## 3. Tech stack & configuration

- **Flutter** (Android target, package `com.aungdev.fly`).
- **Two flavors since 5 Oct 2026** (`android/app/build.gradle.kts`
  productFlavors, dimension `env`; `lib/app_config.dart`):
  - **prod** - `com.aungdev.fly`, label `fly`, Firebase `aung-1756e`
    (`android/app/google-services.json` + `firebase_options.dart`),
    Worker `https://livekit-token-worker.chakaboycom.workers.dev`.
  - **dev** - `applicationIdSuffix .dev` → `com.aungdev.fly.dev`, label
    `Fly Dev`, `versionNameSuffix -dev`, red "DEV" `Banner` (MaterialApp
    builder), Firebase **`fly-dev-58b29`** (Spark plan, Email/Password,
    Firestore Standard `(default)` in nam5, rules = same `firestore.rules` - publish to BOTH projects when rules change) read from
    `android/app/src/dev/google-services.json` (the google-services
    plugin picks the flavor's file; `Firebase.initializeApp(options:
null)` in dev), Worker `https://fly-dev-worker.chakaboycom.workers.dev`
    (part B, 6-7 Oct 2026 - see "Dev backend" below).
  - **Dev backend (6-7 Oct 2026, confirmed):** Worker `fly-dev-worker`
    runs the SAME `cloudflare/livekit_token_worker.js` (deploy code
    changes to BOTH Workers). Secrets (all type Secret):
    FIREBASE_PROJECT_ID=`fly-dev-58b29`, FIREBASE_CLIENT_EMAIL /
    FIREBASE_PRIVATE_KEY_B64 (from a fly-dev-58b29 service-account key;
    the B64 value = the PEM body of `private_key` with header/footer and
    whitespace removed - made in PowerShell straight to the clipboard),
    LIVEKIT_URL / LIVEKIT_API_KEY / LIVEKIT_API_SECRET (separate
    "fly-dev" key in the same LiveKit project), BUNNY_LIBRARY_ID=`771031`,
    BUNNY_API_KEY (dev library), BUNNY_STORAGE_ZONE=
    `fly-images-aungdev756617` + BUNNY_STORAGE_PASSWORD (shared with prod - if it is ever rotated, update BOTH Workers), BUNNY_WEBHOOK_TOKEN,
    SEARCH_ADMIN_TOKEN (random, PowerShell), OPENAI_API_KEY (21 Oct 2026,
    same key as prod - text moderation), BUNNY_CDN_HOSTNAME=
    `vz-6cc91834-d0e.b-cdn.net` (plain Text, 25 Oct 2026 - server-side
    video re-check; prod has `vz-a6ab9346-730.b-cdn.net`). No APP_SHARED_SECRET. D1
    `fly-search-dev` bound as SEARCH_DB (tables auto-created). Bunny
    Stream library `fly-dev` (771031, CDN `vz-6cc91834-d0e.b-cdn.net`,
    "Block direct url file access" OFF, no premium encoding) with Webhook
    URL `https://fly-dev-worker.chakaboycom.workers.dev/bunny-webhook?
token=<BUNNY_WEBHOOK_TOKEN>`. The app picks the video CDN per flavor
    via `AppConfig.bunnyStreamCdnHost` (upload_screen.dart,
    story_screen.dart).
  - The label comes from `resValue("string", "app_name", ...)`
    (`buildFeatures.resValues = true`); the manifest uses
    `@string/app_name`. `pubspec.yaml` has `default-flavor: prod`, but
    always pass `--flavor prod` / `--flavor dev` explicitly.
  - APKs: `build/app/outputs/flutter-apk/app-prod-release.apk` and
    `app-dev-release.apk`. Signing is still the debug key for both.
- **Firebase** — project ID `aung-1756e`. Uses **Firestore** + **Email/Password
  Auth**. **Blaze plan since 4 Oct 2026** (Ko added a card; the Spark
  no-cost quota is still included, so small usage stays $0; a ~25 MYR
  budget alert emails Ko - it does NOT stop spending, so watch for runaway
  reads). Cloud Functions are now possible but NOT used yet (would need
  the Firebase CLI); the Cloudflare Worker (see below) still fills the
  "need a trusted server" role.
  - **(Sep 2026)** The full security rules now live in **`firestore.rules`
    at the repo root**, written from an audit of every Firestore read/write
    in `lib/`. They are still **published by hand** (Firebase Console →
    Firestore → Rules → paste the whole file → Publish) — nothing deploys
    them automatically. Treat the repo file as the source of truth: edit it,
    give Ko the full file, and remind him to paste + Publish. If something
    fails with `permission-denied` after a change, the rules are the first
    suspect. Highlights: owners-only edits for posts/stories/comments/
    profile; others may only toggle their own entry in a `reactions` map;
    chats/calls readable only by the two uids in the room id; `reports` is
    write-only; `videoStatus` is read-only for the app (the Worker writes it
    with a service account, which bypasses rules); `sounds` rules stop anyone
    undoing the report auto-hide (see the Sounds note below); coins may rise
    by at most 10 per write and never go negative.
  - Firestore offline persistence is explicitly configured in `main.dart`
    (`Settings(persistenceEnabled: true, cacheSizeBytes:
Settings.CACHE_SIZE_UNLIMITED)`) — writes queue locally when offline and
    sync automatically when back online; `chat_screen.dart`'s message list
    surfaces this via each message's `metadata.hasPendingWrites` (shows
    "Sending..." instead of "Sent"/"Seen" for a still-queued message — this
    only reflects the _sender's_ own connection, not the recipient's).
- **Video hosting: Bunny Stream** (migrated from Cloudinary in a later
  session — Cloudinary's account was disabled for exceeding its free-plan
  usage quota, and a cost-scaling discussion showed Cloudinary's per-GB
  bandwidth would be far too expensive at real scale vs. a dedicated CDN).
  - Library ID `756617`, CDN hostname `vz-a6ab9346-730.b-cdn.net` (prod;
    Fly Dev uses library 771031 / `vz-6cc91834-d0e.b-cdn.net` - §3
    "Dev backend").
  - The real Bunny API key lives ONLY as a Cloudflare Worker secret
    (`BUNNY_API_KEY`/`BUNNY_LIBRARY_ID`) — never in the Flutter app.
  - **Upload flow (rewritten Sep 2026):** both feed posts
    (`upload_screen.dart`) and video stories (`story_screen.dart`) now go
    through **`video_upload_service.dart`**:
    1. trim (feed only - stories are cut earlier) → `compressVideoForUpload()`
       on the **final, trimmed file** (flutter_compress, 1280px, ~60%; falls
       back to the original if compression fails or doesn't shrink it, and
       logs why via `debugPrint`) — before this, a failed compression on a
       trimmed feed video uploaded the **untrimmed** original, and story
       videos were never compressed at all (a 16s clip was 65 MB on Bunny);
    2. `uploadVideoToBunny()` streams the file **from disk** (not memory) as
       a plain POST to the Worker's `/upload-video` with a real
       `Content-Length`, headers `Authorization` (Firebase ID token, see
       `worker_auth.dart`) + `X-Video-Title` (fixed
       ASCII like `"Fly video"`/`"Fly story"` — HTTP headers can't carry
       Burmese/emoji); rejects 0-byte files and anything over **95 MB**
       (Cloudflare free-plan body limit is 100 MB); timeout **scales with
       file size** (2–25 min, sized for a ~40 KB/s link) and on timeout the
       HTTP client is **closed**, which really aborts the request (a bare
       Dart `.timeout()` only stops waiting while the old upload keeps
       running in the background).
       **Orientation guard (Sep 2026):** unedited phone-camera videos (stored
       sideways + a rotate-90° flag) came out as a LANDSCAPE frame with the
       portrait picture shrunk between black bars — baked into the uploaded
       file (Bunny thumbnails showed the bars), so they looked tiny in the feed
       and stories. Edited videos were fine. The culprit was trim
       (`video_trimmer_2`) and/or compression (`flutter_compress`, whose docs
       say nothing about rotation) — not isolated. `keepVideoOrientation()`
       now compares each step's output with its input using
       `VideoPlayerController.value.size` (already rotation-corrected) and
       keeps the earlier file if portrait/landscape flipped. Videos uploaded
       before this fix stay tiny; re-upload them.
       The Worker creates the Bunny video slot, then relays the body through a
       `FixedLengthStream(Content-Length)` to Bunny's PUT API — so a phone that
       drops mid-upload makes the relay **fail** instead of Bunny silently
       accepting a short/empty file — and **deletes the slot** if anything goes
       wrong, returning an error so the app never creates a post for it.
       **Root cause of the stuck "Processing / 0 Bytes" videos seen on Bunny
       (Sep 2026):** a very slow phone connection (9 KB/s was observed) plus the
       old Worker neither checking the length nor cleaning up. It was not Bunny
       being slow (status.bunny.net showed no incident that day).
       Earlier history: a resumable TUS flow (`/create-video` + a client TUS
       library) was tried before the Worker proxy and produced 0-byte videos
       across two TUS packages; the cause was never pinned down. TUS remains an
       option for true resume-after-disconnect on bad connections, but only if
       the current path still fails in practice.
  - **"Video ready" flow (Sep 2026)** — so nobody but the uploader ever sees
    "Processing" while Bunny encodes: - New video posts/stories are written with `bunnyVideoId` +
    `videoReady: false` (`newVideoReadinessFields()`). - Bunny calls the Worker's
    **`/bunny-webhook?token=<BUNNY_WEBHOOK_TOKEN>`** (set in Bunny →
    Stream → library → Webhook URL; the token is a Worker secret, never
    commit or paste it). On status 3/4 (finished / first resolution
    playable) it writes `videoStatus/{bunnyGuid}` `{ready, failed,
status, updatedAt}` and sets `videoReady: true` on any post/story
    whose `bunnyVideoId` matches (status 5 → `videoFailed: true`). It
    uses the same Firebase service account as `/call-push`, with the
    Datastore OAuth scope, via Firestore's REST API. - Race-proofing: the app creates the doc and **then** calls
    `syncVideoReady()`, which checks `videoStatus/{id}` and flips the
    flag itself if encoding already finished first. - `isVideoVisibleTo(data, myUid)`: since 16 Oct 2026 (posts) and 18 Oct
    2026 (stories, Stories bar) it hides only `videoFailed: true`, and
    never from its own uploader (viewers play the original file while
    Bunny encodes - see the Early-Play and 18 Oct notes at the top).
    Old docs without the field stay visible. - The uploader plays their fresh video **instantly from the local
    file** via `LocalVideoCache` (`local_video_cache.dart`, keyed by
    videoUrl, in-memory only). If the app restarts before encoding ends,
    playback falls back to the network and `_VideoPostItem` shows a
    **"Processing video..."** card that silently retries every 5s for
    Bunny (`.m3u8`) posts under 30 minutes old, instead of "Couldn't
    load". - Confirmed working end-to-end on two phones on 26 Sep 2026. - **Premium Encoding (16 Oct 2026, fly-dev first):** the free
    encoding queue is shared and can be very slow at busy times, so new
    videos stayed hidden for others far too long. Premium = priority
    queue, $0.05/min for HD (max resolution sets the tier: SD ≤480p
    $0.025/min; each extra codec multiplies the price). JIT must stay
    OFF (Bunny Player only). Early-Play (free, plays the original file
    before encoding, makes originals public) is the next thing to try
    if Premium alone isn't fast enough - the app plays `playlist.m3u8`,
    so it may need code changes. - Encoding speed tip given to Ko: in Bunny → Stream → library →
    Encoding, keep only **360p/480p/720p** (fewer renditions = faster
    encoding and less storage cost).
  - **Playback:** the stored `videoUrl` for a Bunny post is the HLS playlist,
    `https://vz-a6ab9346-730.b-cdn.net/<videoId>/playlist.m3u8` —
    `video_player`'s underlying ExoPlayer/AVPlayer plays this as real
    adaptive-bitrate streaming with no extra code, so `playableVideoUrl()` in
    `media_utils.dart` (see §4) doesn't need to do the manual network-based
    quality-URL-swapping it still does for old Cloudinary posts.
  - **Thumbnails:** `cloudinaryThumbUrl()` (kept its old name for git-blame
    continuity, but now handles both) detects a Bunny URL (`b-cdn.net`) and
    returns the sibling `.../<videoId>/thumbnail.jpg` path instead of trying
    to re-extension the URL the Cloudinary way.
  - **Bunny library security setting:** "Block direct url file access" must
    stay **OFF** — when it was accidentally left on, the app's own HTTP
    requests (no browser `Referer` header) were rejected even though Bunny's
    own dashboard player worked fine (browser requests do send a referer).
  - **Known limitation:** an HLS `.m3u8` URL is a small manifest that
    references separate segment files by URL, not a single self-contained
    file — so `VideoDiskCache` (see §4, Recently-Watched Video Local Cache)
    explicitly skips any `videoUrl` containing `.m3u8`. Caching just the
    manifest to disk actively broke playback when reloaded from a local path
    (the manifest's relative segment references can't resolve against a
    `file://` path the way they resolve against the real CDN URL). Bunny
    videos always stream directly for now; true offline HLS caching would
    need downloading every segment and rewriting the manifest to point at
    them locally — not built.
  - **Trim now actually works** (this used to be a no-op - the note below
    is history, kept for context): every picked video is unavoidably routed
    through `TrimEditorScreen` with no way to skip it, so gating uploads on
    "was something trimmed" would've blocked every single upload. Instead,
    right before compression, `upload_screen.dart` (and, for stories,
    `story_screen.dart`) physically cuts the file to the selected range
    using **`video_trimmer_2`** (native MediaExtractor+MediaMuxer on
    Android / AVFoundation on iOS - deliberately not FFmpeg: the
    actively-maintained FFmpeg-for-Flutter forks are GPL-licensed, a real
    risk for a closed-source commercial app). Two earlier packages were
    tried and dropped first: `flutter_native_video_trimmer` lost the
    video's rotation metadata during its trim (trimmed videos rendered
    tiny/wrong-aspect-ratio), and `video_trimmer_2` itself initially failed
    to even build (its own `android/build.gradle` pins an old Gradle
    version incompatible with this project's - that specific failure
    turned out to be a transient network/download issue, not a real
    incompatibility, and building again worked). `TrimEditorScreen` takes
    an optional `maxDurationSeconds` (default 90, used by post uploads;
    stories pass 15 - see below) that caps how large a range
    `VideoEditorController` lets someone select in the first place.
  - **"Borrowed Sound" still has no Bunny equivalent** and is still blocked
    at upload time with a clear message (unlike trim, this genuinely has no
    workaround yet - it needs real audio/video muxing, which nothing in the
    app does client-side today).
  - Old Cloudinary-hosted posts are unaffected by any of the above (all the
    Cloudinary-specific URL transforms already safely no-op on a non-
    Cloudinary/Bunny URL) but remain unplayable unless/until that Cloudinary
    account itself gets reactivated — it's currently still disabled.
- **Profile photos and story images/videos are now on Bunny too**
  (migrated in a later session, after the feed-video migration above).
  - Profile photos (`profile_screen.dart`'s `EditProfileScreen`) and story
    images (`story_screen.dart`) go to **Bunny Storage** (a Storage Zone,
    not Stream - no transcoding needed for a still image) via the Worker's
    `/upload-image` endpoint: a plain PUT pass-through, mirroring
    `/upload-video`'s pattern. Story videos go to **Bunny Stream** via the
    existing `/upload-video`, exactly like feed posts.
  - **Chat photos and voice notes (1 Oct 2026, confirmed on phones)** use
    the same `/upload-image` path (`chat_screen.dart`'s
    `_uploadChatFile()`): file name `{uid}_chat_{ms}.jpg` / `.m4a` (etc.),
    Content-Type `image/jpeg` or the matching audio type, and the message
    stores `https://fly-images-aungdev756617.b-cdn.net/{fileName}`. They
    used to go to Cloudinary (disabled), so sending either failed. Old chat
    photos/voice notes on Cloudinary stay broken. No Worker/rules change.
  - Bunny Storage zone: `fly-images-aungdev756617` (Singapore region -
    its API host is the **region-specific** `sg.storage.bunnycdn.com`, not
    the generic `storage.bunnycdn.com` — using the generic one caused a
    401 Unauthorized that looked like a bad password but wasn't). Its Pull
    Zone's actual hostname is `fly-images-aungdev756617.b-cdn.net` — note
    the dashes are preserved from the storage zone name; an earlier
    hostname without dashes
    (`flyimagesaungdev756617.b-cdn.net`) was a wrong assumption that cost a
    debugging round (Bunny showed "Domain suspended or not configured"
    for the wrong host). Its "Block direct url file access" security
    setting must stay **OFF** - Fly's own HTTP requests carry no browser
    `Referer` header, so turning that on rejects the app while still
    letting Bunny's own dashboard player work (which is what made this one
    confusing to diagnose).
  - Worker secrets for this: `BUNNY_STORAGE_ZONE`, `BUNNY_STORAGE_PASSWORD`
    (the Storage Zone's non-read-only password - the read-only one can't
    upload and returns a 401 too if used by mistake).
  - Like the video-title header before it, an uploaded image's filename is
    sent as an `X-File-Name` header, so it's built server-side-safe (ASCII
    only, e.g. `{uid}_{timestamp}.jpg`) rather than derived from anything
    user-entered.
  - **Story videos are capped to 15 seconds** - both a snappier,
    Stories-like viewing experience and a hard bound on per-story Bunny
    cost. `TrimEditorScreen(maxDurationSeconds: 15)` enforces this at
    selection time (see the Trim note above).
  - **Story videos also get the same speed/filter/text-overlay effects
    step as feed posts** (`VideoEffectsScreen`, reused as-is), run on the
    already-trimmed file with `startSeconds: 0` (unlike
    `upload_screen.dart`, where trim is applied later and effects preview
    against the untrimmed original with an offset). Saved as the same
    `videoSpeed`/`filterType`/`textOverlays` fields on the `stories` doc.
    The story **viewer** (`_StoryViewerScreenState`) applies them at watch
    time exactly like `home_screen.dart` does for feed posts: a
    `ColorFiltered` wrapper (skipped entirely for `filterType: 'none'`,
    same reasoning as the feed - some devices tint even an identity
    filter), positioned text-overlay widgets, and `setPlaybackSpeed` (with
    the progress-bar segment's duration divided by speed, so it still
    finishes in step with the actual sped-up/slowed-down playback).
    **Story photos (Sep 2026)** get their own `PhotoEffectsScreen`
    (`photo_effects_screen.dart`): the same filter presets
    (`kVideoFilterMatrices`) with live thumbnails, text overlays (same
    style/animation/color dialog) and emoji/Klipy stickers, plus music.
    Nothing is baked into the pixels — the original JPEG is uploaded and the
    effects are stored on the story doc (`filterType`, `textOverlays`,
    `imageAspectRatio`). The viewer lays the image out in an `AspectRatio`
    box with that saved ratio so overlays land exactly where they were
    placed; old photo stories without the ratio keep the plain
    `BoxFit.contain` display. The filter uses a `ValueNotifier` so switching
    filters doesn't rebuild the overlays (Ko's flicker rule).
  - **Story music (Sep 2026)** — photo and video stories can pick a sound
    from the existing user-generated `sounds` library (see Sounds below)
    and choose a 15s window (`sound_sync_sheet.dart`). Unlike feed posts,
    nothing is muxed into the file: the story doc stores `soundId`,
    `soundTitle`, `soundOwnerName`, `soundSourceUrl`, `soundStartOffset`, and
    the viewer plays that window on a separate looping player
    (`StoryMusicPlayer` in `story_music.dart`) while muting the video. A
    photo story with music stays up 15s instead of 6s. A "♪ Title · Owner"
    chip under the author opens `SoundScreen` (story pauses, resumes on
    return). Hidden/removed sounds are checked (`isSoundPlayable`) before
    playing. A video story without music can share its own audio as an
    "Original sound" (doc id = story id) if the rights box is ticked.
  - **Stories can now be deleted** by their owner: a delete icon next to
    the viewer's close button (shown only when
    `data['userId'] == the signed-in user's uid`), behind the same
    confirm-dialog pattern `profile_screen.dart` uses for deleting a post.
    Deletes the Firestore doc only (no Bunny-side cleanup - same
    "best-effort" scope as the rest of the app's delete flows) and removes
    it from the viewer's local list so browsing the rest of that batch
    keeps working without reopening the viewer.
- **Sounds & copyright (Sep 2026)** — Fly has **no licensed music**. The
  only music source is the user-generated `sounds` collection (every
  video's own audio can become an "Original sound"). Ko wants to monetize
  later, so the library carries safeguards (`sound_moderation.dart`):
  - **Opt-in sharing:** a "Let others use my sound — I created this audio or
    have the rights to share it" checkbox (`SoundRightsCheckbox`), **off by
    default**, on feed uploads and video stories. Unticked → the video posts
    normally but no `sounds` doc is created (feed `soundId` is `''`).
  - **Report:** flag icon on `SoundScreen` (owner sees a delete icon
    instead). Writes a `reports` doc (`targetType: 'sound'`) and adds the
    reporter's uid to `sounds/{id}.reportedBy` (arrayUnion, so one person
    counts once).
  - **Auto-hide:** `kSoundReportHideThreshold = 5` distinct reporters →
    hidden from the library, sound page and story playback, with no manual
    step. Review in the Firebase Console by setting `status`: `'approved'`
    (show again, ignore reports) or `'removed'` (hide for good). Owners can
    set their own sound to `'removed'`; only the Console can approve.
  - **Policy page:** Settings → "Copyright & Sounds"
    (`CopyrightPolicyScreen`), with a takedown contact email from
    `kCopyrightContactEmail` (set by Ko; the repo is public, so it's visible).
  - Discussed but **not built yet**: a strike system (block sharing after 3
    removed sounds), automatic song recognition before sharing (AudD API,
    ~$5 per 1,000 checks after 300 free), and direct MP3 upload (only
    planned after recognition exists). Licensed catalogs were ruled out for
    now: Jamendo's API is free only for non-commercial use; Epidemic Sound's
    Partner API is free to prototype but going live is paid (price via
    sales). A lawyer should review the Terms before monetizing.
- **Bunny billing (Sep 2026):** Bunny is prepaid, not free: encoding is free,
  storage from $0.01/GB, delivery from $0.005/GB, **$1/month minimum**. Ko's
  account was on a **14-day free trial ($20 credit) ending around 3 Oct
  2026**, with $0.00 real balance — trial credit disappears when the trial
  ends, and a $0 balance can suspend Stream/Storage (all videos, photos,
  stories). **Done 3 Oct 2026:** the trial expired (trial usage was
  $0.00), Ko filled in billing info (individual, his own name, a Malaysian
  address - no company) and recharged **$10** by card (bank 3-D Secure
  approval); confirmed working. When the balance runs low, recharge again
  (Billing → Overview → Recharge Account); auto-recharge, if offered, avoids
  a surprise lockout. Cost-saving to do: switch Stream delivery to the
  **Volume** network if the library settings allow (Asia: ~$0.005/GB vs
  ~$0.03/GB standard) and cap quality at 720p. Cloudflare Worker stays on its free plan either way — keeping calls
  and push working even if Bunny lapses was one reason not to move the
  Worker to Bunny Edge Scripting.
- **LiveKit** (video/voice calls + live streaming) — Cloud project (NOT
  self-hosted), free "Build" plan, **no card on file** (5,000 WebRTC
  participant-minutes + 50GB data transfer per month, hard cap since there's
  no billing to overflow into — requests just start failing past that). Live
  streaming with many viewers burns through this far faster than 1:1 calls,
  since minutes are counted per participant (e.g. 1 host + 50 viewers for 30
  minutes ≈ 1,530 minutes in one stream). Actual usage checked in a later
  session: ~49 minutes / ~12MB over 7 days — nowhere near the limit at
  current (testing-scale) usage.
  - The token server is a **Cloudflare Worker**
    (`livekit-token-worker.chakaboycom.workers.dev`; source now copied into
    this repo at **`cloudflare/livekit_token_worker.js`**, chosen
    specifically to avoid needing Firebase Blaze billing). **Auth (Sep
    2026):** every route except the Bunny webhook requires
    `Authorization: Bearer <Firebase ID token>`; the Worker verifies the
    RS256 signature against Google's public JWKs
    (`securetoken@system.gserviceaccount.com`, cached per Cache-Control)
    and checks `aud`/`iss` = `FIREBASE_PROJECT_ID`, `exp`, `iat`, `sub`.
    The app gets the header from `workerAuthHeaders()` in
    `lib/screens/worker_auth.dart`. The old `X-App-Secret` header was
    only accepted while the `APP_SHARED_SECRET` Worker secret existed -
    **that secret was deleted from the prod Worker on 7 Oct 2026**
    (confirmed: search, calls, photo upload still work), so the leaked
    value is now useless. The legacy branch in `authenticateCaller()` is
    harmless dead code (it needs the secret) and can be removed later.
    `/upload-image` also requires `X-File-Name` to start with the caller's
    own `uid_` (token callers). Routes:
    - `POST /token` — mints a LiveKit access token (`LIVEKIT_API_KEY`/
      `LIVEKIT_API_SECRET`/`LIVEKIT_URL` secrets).
    - `POST /call-push` — sends an FCM push (Google service-account OAuth2
      flow; `FIREBASE_PROJECT_ID`/`FIREBASE_CLIENT_EMAIL`/
      `FIREBASE_PRIVATE_KEY_B64` secrets) to wake a phone for an incoming
      call even if Fly is fully closed — see `firebaseMessagingBackgroundHandler`
      in `main.dart`. Body field `type` (Sep 2026): omitted/`'incoming_call'`
      = ring (needs `callerName`); `'call_cancelled'` = stop ringing (needs
      only `fcmToken` + `roomName`). Defaulting to incoming keeps old app
      builds working. `'chat_message'` (1 Oct 2026, confirmed) = new chat
      message (needs `fcmToken`, `chatId`, `senderName`; optional
      `senderPhoto`, `text`); the Worker rejects it (403) unless the
      verified caller uid is one of the two ids in `chatId`, sets
      `senderId` to that uid itself, and trims text (300) / name (80) to
      stay under FCM's 4 KB data limit.
    - `POST /friend-push` **(4 Oct 2026, confirmed)** — body
      `{type: 'friend_request' | 'friend_accept', receiverId}` only.
      `handleFriendPush` reads Firestore with the service account
      (`firestoreGetFields`, DATASTORE_SCOPE): 403 unless
      `users/{receiver}/friendRequests/{caller}` (request) or
      `users/{caller}/friends/{receiver}` (accept) exists for the
      VERIFIED caller; takes the receiver's `fcmToken` and the caller's
      `displayName`/`photoUrl` from their user docs (never from the app);
      sends FCM data `{type, senderId, senderName, senderPhoto}`, high
      priority. Returns 200 with `{"skipped":"no fcmToken"}` when the
      receiver has no token. uids are checked with `isSafeUid` (letters/
      digits only - they go into a Firestore path).
    - `POST /activity-push` **(12 Oct 2026, confirmed; deployed to BOTH
      `fly-dev-worker` and prod `livekit-token-worker`)** — body `{receiverId,
notificationId}` only. `handleActivityPush` reads
      `users/{receiverId}/notifications/{notificationId}` with the service
      account and refuses unless `type` is `comment`/`reply` (or, 13 Oct
      2026, `comment_reaction` - both Workers), `fromId` ==
      the VERIFIED caller and the doc is < 10 minutes old; takes the
      receiver's `fcmToken` from Firestore; sends FCM data `{type:
'activity', kind, replyKind, senderId, senderName, senderPhoto, text,
postId, commentId}` (text from the doc, trimmed). Has
      `console.log('activity-push: ...')` lines (receiver, token tail, FCM
      status) - watch with `npx wrangler tail fly-dev-worker`.
    - **Search (4 Oct 2026, confirmed)** — Cloudflare **D1** database
      `fly-search`, bound as `env.SEARCH_DB` (Settings → Bindings), free
      plan (500 MB per DB, 5M rows read / 100k written per day - since
      1 Sep 2026 queries ERROR when a daily limit is hit; Workers Paid
      ~$5/mo lifts it to 10 GB/DB). Tables `users(uid, name)` and
      `posts(post_id, owner_id, caption, tags, created_at)` mirrored into
      FTS5 `users_fts` / `posts_fts` (external content, **trigram**
      tokenizer) by triggers, so every upsert is ONE statement (free plan
      = 50 D1 queries per request); `ensureSearchSchema()` creates it all
      on first use. Upserts only write when the text changed.
      `POST /search {q}` → `{users:[uid], posts:[postId]}` (max 20 each;
      3+ chars = FTS phrase match anywhere in the text, 1-2 chars = name /
      tag prefix LIKE; punctuation stripped, so `#travel` → `travel`).
      (Superseded 20 Oct 2026: fuzzy OR-of-trigrams + Zawgyi->Unicode
      normalization, short queries also search captions - see the 20 Oct
      note at the top.)
      `POST /search-sync-me` reads the caller's `users/{uid}` from
      Firestore itself and upserts their name; if the doc is gone
      (account deleted - profile_screen.dart calls it right before
      `user.delete()`) it deletes the user row AND all their posts
      (`owner_id`) from D1. `/bunny-webhook` upserts a post into search when its video
      becomes ready (best-effort, never fails the webhook).
      `GET /search-backfill?token=<SEARCH_ADMIN_TOKEN>&what=users|posts`
      (no Firebase sign-in; token must be letters/digits only - `#&+%`
      break the URL) copies existing docs 40 per page with a "Next page"
      link; run once 4 Oct 2026. Re-run it any time search looks out of
      sync. Known gap: deleted users/posts stay in D1 (harmless - the app
      drops IDs Firestore doesn't return); a cleanup can come later.
    - **Trending on Fly (5 Oct 2026, confirmed)** — D1 table
      `search_hits(day 'YYYY-MM-DD' UTC, term, uid)`, PRIMARY KEY (day,
      term, uid) WITHOUT ROWID + index (uid, day). `POST /search-log {q}`
      cleans the word like `/search`, lowercases it (2-40 chars) and runs
      ONE `INSERT OR IGNORE ... SELECT ... WHERE` that only inserts if the
      word matches at least one post (FTS phrase for 3+ chars, tag prefix
      for 2) and the person logged < 30 words today; 2% of calls also
      delete days older than 8. `POST /search-trending` → `{terms:[..]}`:
      words searched by >= `TRENDING_MIN_PEOPLE` (2 for now, so two test
      phones work - raise it as Fly grows) different people in the last
      7 days, most people first, max 8; cached 10 minutes per Worker
      instance (so a new trend can take ~10 min to show).
      `/search-sync-me` on a deleted account also deletes their
      `search_hits` rows.
    - `POST /create-video` — kept for potential future use (mints a
      presigned Bunny TUS signature) but **not currently called** by the app.
    - `POST /upload-video` — the video upload proxy described above
      (length-checked, cleans up failed slots).
    - `GET /delete-account` (3 Oct 2026, confirmed) — public, no sign-in,
      English-only page required by Google Play ("delete your account
      without the app"): how to delete in the app (Profile → ⋮ → Delete
      account), a request form (email\*, Fly name, reason, "I understand"
      checkbox), and what is deleted / what may remain. Fly gradient,
      glass cards, waving 🐦, confetti on success. The HTML lives in the
      Worker as `DELETE_ACCOUNT_PAGE_HTML` (a `String.raw` template, so
      keep it free of backticks and `${`). Live URL:
      `https://livekit-token-worker.chakaboycom.workers.dev/delete-account`
      — this is the link for Play Console → App content → Data safety
      (data deletion questions). The page promises deletion within 30
      days and backups cleared within 90 days.
    - `GET /privacy` (20 Oct 2026, confirmed) — public Privacy Policy page
      (English), see the 20 Oct note at the top; `PRIVACY_PAGE_HTML`.
    - `POST /delete-request` — the page's form, no sign-in. Only STORES a
      request (`deletionRequests/{uuid}`, status `pending`) via the
      service account; never deletes anything. Bot guards: hidden
      `website` honeypot and a <2.5s-on-page check both "succeed"
      silently without storing; body ≤4 KB; email validated.
    - `POST /bunny-webhook?token=...` — called by Bunny, not the app;
      authenticated by the `BUNNY_WEBHOOK_TOKEN` secret in the URL; sets
      `videoReady` (see "Video ready" flow above).
    - `POST /upload-image` — plain pass-through PUT to Bunny Storage, used
      for profile photos, story images and chat photos/voice notes (see the profile/story note
      further down in this section).
  - Confirm the current token-fetch code path in `video_call_screen.dart`
    (constant `kTokenServerUrl`, a plain top-level `const` imported with a
    `show` clause by other files; auth headers come from
    `worker_auth.dart`) before changing call logic.
  - **Caller ring-back tone:** while the caller is waiting for the callee to
    pick up, `video_call_screen.dart` plays a code-generated "beep beep beep"
    WAV tone (same generated-WAV-bytes approach as the chat "ding" in
    `main_navigation_screen.dart`) via `audioplayers`, starting once the
    caller's own room connection succeeds and stopping once the callee joins
    or the call ends. Only the caller hears it — the callee has their own,
    separate incoming-ringtone via CallKit. Needed an explicit
    `AndroidUsageType.voiceCommunicationSignalling` `AudioContext` — some
    Android OEM skins (confirmed: Vivo/Funtouch) silently mute a plain
    media-stream sound during an active voice-communication-mode call unless
    it's tagged as an in-call signalling tone specifically.
  - **Speaker toggle:** the in-call speaker button used to do nothing
    audibly — root cause was calling `Helper.setSpeakerphoneOn()`
    (flutter_webrtc's old API), which LiveKit's client SDK disables/bypasses
    now that it owns the platform audio session itself. Fixed by switching to
    LiveKit's own `AudioManager.instance.setSpeakerOutputPreferred(enabled,
force: enabled)` — used for both the video-call default-to-speaker
    behavior and the manual toggle button. If any other audio-routing issue
    comes up in calls, check for `Helper.*` calls first; they may be silent
    no-ops now.
  - **Known, not-yet-fixed call bugs** (found in a later session):
    1. If the callee's Fly app is **fully closed** (not just backgrounded)
       when they tap Decline on the native incoming-call UI, the caller is
       never notified (Firestore never gets the `status: 'declined'` write).
       Confirmed as a known, actively-unresolved limitation of the
       `flutter_callkit_incoming` plugin itself when the app process isn't
       running — there's no Dart isolate alive to receive the event. The
       existing 45s no-answer timer in `video_call_screen.dart` is the only
       current mitigation (the caller gives up automatically, just not
       instantly).
    2. **Caller hangs up before the callee answers — FIXED for app
       open/backgrounded (27 Sep 2026, confirmed on two phones).**
       `_listenForIncomingCalls` in `main_navigation_screen.dart` now
       handles Firestore's `DocumentChangeType.removed` (fires when the
       call doc's `status` leaves `'ringing'`) via
       `_handleCallLeftRinging()`. The doc inside a `removed` change can
       still hold the OLD data, so it re-reads the doc with a plain
       `get()` and only dismisses when the status is `'ended'` (or the doc
       is gone) — never on `'accepted'`, which would kill the call being
       answered. It dismisses with `CallKitService.dismissIncomingCall()`
       (`FlutterCallkitIncoming.endCall(id)` only — deliberately **not**
       `endAllCalls()`, which would also end another active call). The
       caller's 45s no-answer timer also writes `'ended'`, so both phones
       now stop together. Gotcha: `GetOptions(source: Source.server)`
       doesn't compile in that file — `audioplayers` also exports a
       `Source` class (ambiguous import).
       **App fully swiped away — also FIXED (28 Sep 2026, confirmed on
       two phones):** when the caller ends a call the other side never
       joined (`!fromIncomingCall && !_remoteJoined` in
       `video_call_screen.dart`'s `_endCall()` — covers hanging up and the
       45s timer), it also calls `sendCallCancelledPush(roomName)`
       (`call_push_service.dart`; reads `calleeId` from `calls/{roomName}`,
       then their `fcmToken`) → Worker `/call-push` with
       `type: 'call_cancelled'` → high-priority data message →
       `firebaseMessagingBackgroundHandler` in `main.dart` calls
       `dismissIncomingCall()` (no Firebase init needed for that). If the
       app is still running, both the Firestore path and the push fire;
       dismissing twice is harmless. Best-effort: a late push or an OEM
       battery restriction falls back to the 45s ring duration.
- **Rendering engine: Impeller is explicitly DISABLED.**
  `android/app/src/main/AndroidManifest.xml` sets
  `io.flutter.embedding.android.EnableImpeller` to `false`. This was a
  deliberate, confirmed fix for a long-investigated bug where
  `FullScreenVideoScreen` (opened by tapping a Home video) showed ghost/
  duplicated Like/Comment/Share/Save/View/Sound UI — traced to an Impeller GPU
  compositing artifact during page navigation (a known Impeller issue class,
  not a Fly code bug). **Do not re-enable Impeller or remove this manifest
  entry without re-testing that screen specifically** — many other hypotheses
  (SafeArea, Firestore stream recreation, VideoPreloadCache, route transition
  animation, Positioned/RenderBox layout) were exhaustively investigated and
  ruled out first; the home_screen.dart layout code itself was confirmed
  correct via a temporary debug-border diagnostic.
- **Network resilience:** Fly has an explicit set of behaviors for a poor/no
  connection, all already built (see `network_service.dart` and the file
  list in §4 for exactly what each piece does): a live network-status banner,
  adaptive video quality (Cloudinary posts only — Bunny's HLS is naturally
  adaptive), load-error retry UI, upload retry-on-blip, Firestore offline
  persistence, and disk caching of recently-watched (Cloudinary) videos for
  offline replay.
- **Local storage:** `shared_preferences` is used for small, device-local,
  non-sensitive data only — currently the "recent accounts" quick-switch list
  on the login screen (`recent_accounts.dart`; stores name/email/photo, **never
  a password**). Anything that should sync across a user's devices or survive
  a reinstall goes in Firestore instead (e.g. `hasSeenOnboarding`,
  `sawSwipeHint`, presence fields — all on the user's Firestore doc, not in
  shared_preferences).
- **Native Android foreground services** (Kotlin, under
  `android/app/src/main/kotlin/com/aungdev/fly/`), both started/stopped from
  Dart via the shared `kBackgroundChannel` (`MethodChannel('fly/background')`,
  declared in `video_call_screen.dart`) and handled in `MainActivity.kt`:
  - `CallForegroundService.kt` — keeps the app alive for the duration of a
    call (`setCallActive`/`clearCallActive`), so Android doesn't suspend Fly
    just because the person switched apps mid-call.
  - `PresenceForegroundService.kt` — keeps the app alive for as long as
    someone is logged in (`startPresenceService`/`stopPresenceService`,
    started in `main_navigation_screen.dart`'s `initState()`), so the online-
    status heartbeat keeps refreshing `lastActive` in Firestore even with the
    screen off/locked. Both are independent of each other and both require a
    persistent, low-priority ("Silent") notification — this is a real Android
    OS requirement for any foreground service, not something that can be
    hidden entirely.
  - Both mirror the same pattern: `startForeground()` with an
    `IMPORTANCE_MIN` notification channel, `START_STICKY`, and a safety-net
    stop in `MainActivity.onDestroy()`.
  - **Cost flag for later:** the 20s presence heartbeat writes to Firestore
    per online user is cheap at current testing scale but was flagged in a
    cost-scaling discussion as a real secondary cost risk once user count
    grows meaningfully (est. $1-3K/month at ~300K DAU) — worth reconsidering
    (e.g. moving to Realtime Database's `onDisconnect()`) well before that
    point, not urgent now.

### Key packages (pubspec.yaml)

(Checked against `pubspec.yaml` on 27 Sep 2026.)

firebase_core, firebase_auth, firebase_storage, cloud_firestore,
firebase_messaging, shared_preferences, http, connectivity_plus,
image_picker, video_player, flutter_compress, video_trimmer_2,
cached_network_image, flutter_cache_manager, video_editor, share_plus,
flutter_local_notifications, livekit_client, flutter_webrtc, audioplayers,
path_provider, flutter_sound, permission_handler, wakelock_plus, camera,
google_mlkit_face_mesh_detection, google_mlkit_translation,
google_mlkit_language_id, device_info_plus, android_intent_plus,
flutter_callkit_incoming, proximity_sensor, uuid, url_launcher, gal,
cupertino_icons.

- `google_mlkit_translation` / `google_mlkit_language_id` are pinned to
  **0.13.x** on purpose: 0.14 needs `google_mlkit_commons ^0.12`, which
  conflicts with `google_mlkit_face_mesh_detection ^0.4.2` (needs commons
  ^0.11). Don't bump one ML Kit package alone.
- `connectivity_plus` must stay on **^7.x** (`livekit_client` >= 2.6
  requires it).
- `wakelock_plus` keeps the screen on while watching videos, in calls and
  on live screens.
- No `bunny_dart`, `tus_client`, `tusc`, or `cross_file` — all were tried
  and removed during the upload-mechanism debugging described above; the
  final Bunny upload path only needs the `http` package.
- No FFmpeg package on purpose (GPL licensing risk for a closed-source
  commercial app) — see the Trim note in §3.

### Build toolchain (bleeding-edge but working)

AGP 8.11.1 (upgraded from 8.9.1 on 1 Oct 2026, confirmed — only the
`com.android.application` version in `android/settings.gradle.kts`
changed; Gradle 9.1.0 already met AGP 8.11's minimum of 8.13), Gradle
9.1.0, JDK 25, compileSdk 36.
⚠️ **Don't run `flutter upgrade` casually.** Builds warn that 11 plugins
still apply the Kotlin Gradle Plugin (camera_android_camerax,
device_info_plus, flutter_callkit_incoming, flutter_compress,
flutter_webrtc, livekit_client, package_info_plus, proximity_sensor,
share_plus, video_trimmer_2, wakelock_plus) and that "future versions of
Flutter will fail to build" with them. Upgrade Flutter only after those
plugins ship Built-in Kotlin versions (or be ready to roll back).
Other build warnings (`source value 8 is obsolete`, deprecated API notes,
`restricted method in java.lang.System`) come from plugins/Gradle and are
harmless.
⚠️ Never edit gradle/dart/XML files with Notepad or PowerShell here-strings
(they inject a BOM / strip characters). Use VS Code only.
`.gitignore` ignores `/build/` and (since Sep 2026) `/android/build/`. Git on
Ko's Windows machine prints harmless "LF will be replaced by CRLF" warnings
for files the assistant writes.
⚠️ A one-time gotcha unrelated to this project's own code: Windows's "Smart
App Control" security feature can block Flutter's own bundled tools (e.g.
`font-subset.exe`) from running at all, surfacing as a generic
`ProcessException`/"Application Control policy has blocked this file"
during `flutter build`. Fix is on Ko's machine (Windows Security → App &
browser control → turn Smart App Control off, then restart) — not a code
issue if this comes up again.

---

## 4. File structure (all under `lib/`, unless noted)

- `search_service.dart` **(4 Oct 2026, confirmed)** — the app side of
  search: `SearchService.search(q)` → Worker `/search` → IDs → reads those
  docs with `whereIn(FieldPath.documentId)` (max 30), keeps D1's order,
  drops me, blocked people, `videoFailed`, and others' `videoReady ==
false` posts; throws `SearchException` with a friendly message.
  `SearchService.syncMe()` - once per app run from
  `MainNavigationScreen.initState` (after `BlockService.start()`).
  Trending (5 Oct 2026): `SearchService.logSearch(q)` (fire-and-forget,
  each word once per app run) → Worker `/search-log`;
  `SearchService.loadTrending()` fills the `SearchService.trending`
  ValueNotifier (max 8) from `/search-trending` at most every 10 min,
  showing the phone's last copy first (SharedPreferences
  `fly_trending_searches`).
- `app_config.dart` **(5 Oct 2026)** — dev/prod switch:
  `AppConfig.isDev` (`appFlavor == 'dev'`, a compile-time const),
  `AppConfig.workerUrl` (dev / prod Worker), `AppConfig.firebaseOptions`
  (null in dev → native google-services.json; `DefaultFirebaseOptions`
  in prod). `kTokenServerUrl` in video_call_screen.dart = `workerUrl`,
  so every Worker call follows the flavor. All 3
  `Firebase.initializeApp` calls in main.dart use `firebaseOptions`.
  `AppConfig.bunnyStreamCdnHost` (6 Oct 2026) = the Bunny Stream video
  CDN per flavor (prod `vz-a6ab9346-730`, dev `vz-6cc91834-d0e`), used
  by upload_screen.dart and story_screen.dart. Photo CDN
  (`fly-images-aungdev756617.b-cdn.net`) is shared by both flavors.
- `main.dart` — app entry, Firebase init (+ explicit Firestore offline-
  persistence settings, see §3), auth gate / auto-login (`_ensureUserDoc`
  creates the user's Firestore doc on first login),
  `firebaseMessagingBackgroundHandler` for incoming-call and
  `call_cancelled` push data messages,
  starts `NetworkService.instance.init()` after `runApp()`.
- `network_service.dart` — app-wide `NetworkService` singleton
  (`ValueNotifier<NetworkStatus>` with offline/weak/good), probes
  `https://www.gstatic.com/generate_204` periodically for real latency (not
  just "is an interface connected"). Read by `media_utils.dart`'s
  `playableVideoUrl()` (Cloudinary posts only) and by `upload_screen.dart`
  (fail-fast if offline before attempting an upload). Also drives the top-of-
  screen status banner in `main_navigation_screen.dart` (red=offline,
  amber=weak, via a `_TopBars` widget stacked above the existing minimized-
  call bar).
- `friend_service.dart` **(4 Oct 2026, confirmed on two phones)** —
  Friends, separate from Followers (Follow = see videos, one-sided;
  Friends = both agreed, will be required to chat/call from step 3).
  Singleton like `BlockService`: `start()` (safe to call many times - the
  profile's `_FriendButton` calls it; not yet in main_navigation) listens
  to `users/{me}/friends` and `users/{me}/friendRequests` and exposes
  `friends` / `incoming` ValueNotifiers (`setEquals`-guarded) +
  `isFriend()` / `hasIncoming()`. `watchSentRequest(other)` streams my own
  request doc under the other person. Actions: `sendRequest` (auto-accepts
  if they already asked me), `cancelRequest`, `accept` (one batch: both
  `friends` docs + both request docs deleted), `decline` (they aren't
  told), `unfriend` (both docs). Send/accept drop a `friend_request` /
  `friend_accept` in-app notification AND (4 Oct 2026) call
  `sendFriendPush` (`call_push_service.dart` → Worker `/friend-push`,
  unawaited, best-effort) for the phone notification.
  `FriendStatus` enum: none / requested / incoming / friends.
  `loaded` (ValueNotifier<bool>, Friends step 3) turns true on the first
  friends snapshot - screens show nothing (not the "not friends" UI) until
  then. `start()` is called by the profile button, `ChatScreen`,
  `ChatThreadScreen` and the story viewer (`_StoryViewerPage`).
- `screens/friend_requests_screen.dart` (since 4 Oct 2026 late: a request
  whose sender's `users/{uid}` no longer exists is hidden and declined
  once via `_dropStale` - that's how requests a deleted account SENT get
  cleaned up) **(4 Oct 2026, Friends step 2,
  confirmed)** — everyone who sent me a request (`users/{me}/
friendRequests` ordered by `createdAt` desc, stream built in initState),
  each sender's `users/{uid}` read once (Future cached in a map, so rows
  don't flicker). Facebook layout: avatar (gradient ring + sparkle when
  online) / name / time ago, then **[Confirm]** (Fly gradient, spring +
  haptic) **[Delete]**. A handled row hides at once (`_handled` set +
  AnimatedSize) instead of waiting for Firestore; Confirm shows "You and
  X are now friends 🎉". Blocked senders hidden. Friendly empty / error
  state (`_EmptyState`). Opened from `chat_screen.dart`'s AppBar
  (`_FriendRequestsAction`: people icon + gradient count badge that
  elastic-pops in; a `ValueListenableBuilder` on `FriendService.incoming`
  so the list itself never rebuilds; `ChatScreen.initState` now also calls
  `FriendService.instance.start()`) and from a `friend_request`
  notification.
- `block_service.dart` **(30 Sep 2026, confirmed on two phones)** —
  app-wide two-way blocking, like Facebook/Messenger. `block(uid)` writes
  in ONE batch `users/{me}/blocked/{them}` + a mirror
  `users/{them}/blockedBy/{me}` (and removes my follow of them, plus -
  since 4 Oct 2026 - the friendship and any friend request either way);
  `unblock(uid)` deletes both. `BlockService.instance.start()` (called in
  `main_navigation_screen.dart` initState, follows auth changes) listens to
  both lists and exposes `blockedByMe`, `blockedMe` and `hidden` (union)
  as ValueNotifiers + `isHidden(uid)` (`hidden` only notifies when the set
  really changes — `setEquals`, 1 Oct 2026); old blocks get their mirror
  back-filled on start. Everything reads `hidden`, so BOTH people vanish
  for each other: Home feed + Reels + comments/replies (`home_screen.dart`,
  listener instead of their old per-screen `blocked` streams), Stories bar
  (and so the viewer), chat list + online strip, search/discover,
  notifications, public profile (`_BlockedProfileView`: blocker sees "You
  blocked this account" + Unblock, the blocked person just "This account
  isn't available"). A chat thread with a blocked person replaces the input
  with a banner (Unblock for the blocker) and hides the call buttons.
  **Rules enforce it too:** `blockedInRoom(roomId)` (uses `otherInRoom`)
  denies new `chats/*/messages` and any call doc going to 'ringing'
  between blocked people; `blockedBy` is readable only by its owner,
  creatable/deletable only by the blocker. Follow isn't restored on unblock
  (same as Facebook). Since 4 Oct 2026 the same three places also need
  `areFriends(roomId)` (`exists users/{me}/friends/{other}`) - see
  `friend_service.dart`.
- `chat_delivery_service.dart` **(1 Oct 2026, confirmed on two phones)** —
  Messenger-style "Delivered". `ChatDeliveryService.instance.start()`
  (called next to `BlockService.instance.start()` in
  `main_navigation_screen.dart`, follows auth changes) listens to my
  `chats` (participants array-contains me); when a chat's
  `lastSenderId` is the other person and `lastMessageAt` is new, it
  fetches their messages with `seen == false` (two equality filters, no
  composite index) and sets `delivered: true`. Only messages actually on
  this phone get marked. `ChatDeliveryService.markChatDelivered(chatId)`
  (static, waits up to 5s for the restored auth user) is what the
  background push handler uses when Fly is closed.
- **Chat message push (1 Oct 2026, confirmed on two phones)** — like the
  call push. Sender: `chat_screen.dart`'s `_notifyOther()` (new message
  AND reactions) calls `sendChatPush()` (`call_push_service.dart`) →
  Worker `/call-push` `type: 'chat_message'` → FCM data message →
  receiver's `firebaseMessagingBackgroundHandler` (`main.dart`, runs only
  while Fly isn't in the foreground, including fully closed) shows the
  notification and marks the chat delivered. Notifications use one id
  per conversation (`NotificationService.chatNotificationId(chatId)`),
  so a newer message replaces the older one; payload
  `{userId,name,photo}` → tap sets `NotificationService.pendingChat` (also
  from `getNotificationAppLaunchDetails` on a cold start) →
  `MainNavigationScreen._openPendingChat` opens `ChatThreadScreen`.
  `MainNavigationScreen._listenForNewMessages` (the in-app alert) now:
  alerts only for a NEW `lastMessageAt` (a call's `lastCallAt` update
  used to re-alert the old message), also on brand-new chat docs, skips
  blocked people and the chat on screen (`currentOpenChatId`, a
  top-level var in `chat_screen.dart`), dings only in the foreground,
  and in the background waits 4s and shows its own notification only if
  the push's isn't in the tray (`isChatNotificationShowing`) - no double
  alerts. Opening a chat cancels its notification. Story replies
  (`story_screen.dart`'s `_sendReply`) send the same push too (1 Oct 2026,
  confirmed) and are created with `delivered: false`. vivo phones may need
  Settings → Battery → Fly → allow background activity.
- `video_disk_cache.dart` — `VideoDiskCache` singleton wrapping
  `flutter_cache_manager` (7-day stale period, max 60 cached videos). Used by
  `home_screen.dart`'s `_initializeVideo()` to check for/save a previously-
  watched **Cloudinary** video on disk for instant/fully-offline replay —
  explicitly skipped for any Bunny (`.m3u8`) URL, see §3.
- `screens/login_screen.dart` — auth. Has: a gradient, glowing, sparkle-
  animated "Fly" logo; **"Flyla"** the bird mascot (bouncing animation) that
  reacts contextually — different emoji/speech-bubble message depending on
  which field is focused, or shows the login error in its speech bubble
  instead of a plain red error line; a **"Continue as"** row of recent-
  account chips (see `recent_accounts.dart`) that pre-fill the email field
  (never the password) when tapped; and a **"Forgot password?"** link that
  opens a dialog collecting an email, calls Firebase Auth's
  `sendPasswordResetEmail()`, and offers an **"Open Gmail"** action
  (`url_launcher`, deep-links to `https://mail.google.com/mail/u/0/#inbox`)
  once the link is sent. Password reset itself always happens on Firebase's
  own hosted page (opened from the emailed link), not inside the app — no
  custom code/token flow was built for this, to stay on the Spark plan.
- `screens/signup_screen.dart` — account creation, with a **date-of-birth
  picker and a 13+ age gate** (signup is blocked under 13 — needed for Play
  Store, given chat, live streaming and gifting; checked in the app only,
  the birth date is not saved to Firestore). Has a show/hide password
  eye icon like the login screen.
- `screens/recent_accounts.dart` — local-only (`shared_preferences`) store of
  previously logged-in accounts' name/email/photo, capped at 5, for the login
  screen's quick-switch chips. Deliberately never stores a password.
- `screens/onboarding_screen.dart` — **"Flyla"** mascot's 4-step onboarding
  tour (bouncing emoji + speech-bubble cards, swipeable, Skip button), shown
  to a brand-new user exactly once after their first login. Triggered from
  `main_navigation_screen.dart`'s `_maybeShowOnboardingOnce()`, which checks/
  sets a `hasSeenOnboarding` flag on the user's Firestore doc (same pattern as
  the pre-existing `sawSwipeHint` flag) — chained so it always finishes before
  the swipe hint gets its turn.
- `screens/main_navigation_screen.dart` — the shell. **Unread badge (4 Oct 2026,
  confirmed):** `_unreadTotal` (ValueNotifier<int>) = sum of
  `chats/{id}.unread.<me>` over `_lastChatDocs` (kept by the existing
  `_listenForNewMessages` chats listener; `_recomputeUnread` also runs
  when `BlockService.hidden` changes, blocked people skipped). The Chat
  item in `_buildMenuItem` has a Positioned `ValueListenableBuilder`
  gradient pill (elastic pop, "99+") so only the badge rebuilds. Known
  nit: its builder parameter is named `count` (analyzer info
  avoid_types_as_parameter_names) - rename next time.
  - Tabs (checked 27 Sep 2026): **Home, Chat, Upload, Profile, Live**.
    Home and Chat are swipeable via a `PageView` (both stay mounted
    simultaneously — needed so the swipe feels responsive), with a one-time
    swipe hint (`sawSwipeHint`). Upload, Profile and Live are tap-only;
    Live opens a "Go Live" dialog → `GoLiveScreen`. The old standalone
    Shorts/Reels tab was **removed** — videos only live on Home. **Not**
    `IndexedStack` (that was deliberately removed previously because it kept
    every tab's videos alive/competing for playback). Gifting and the
    wallet are not tabs (wallet opens from the Profile AppBar).
  - Draggable circular **"orbit" menu button** (glass look, cyan glow,
    orbit-ring + sparkle icon that swaps to an **X** when open) that can be
    placed anywhere on screen, including over the video. It toggles the
    small tab pill fixed at the very bottom (horizontally scrollable). The
    active tab has **no background box** — a small satellite dot orbits the
    active icon instead (deliberately, so less of the video is covered).
  - **Back button:** from any tab, the phone's back button returns to Home
    first; on Home, pressing back again within 2 seconds exits
    (`PopScope`).
  - `_TopBars`: stacks the network-status banner above the minimized-call bar
    at the top of the screen (see `network_service.dart` above).
  - In-app "ding" sound on new messages; incoming-call listening/UI (see the
    call bugs in §3 — `_handleCallLeftRinging()` here stops the callee's
    ringing screen when the caller hangs up first).
  - Runs the **online-presence heartbeat**: on `initState()`, writes
    `isOnline: true` + `lastActive: serverTimestamp()` to the user's Firestore
    doc, refreshes it every 20s via a `Timer.periodic`, and starts
    `PresenceForegroundService.kt` so the heartbeat keeps running with the
    screen off/locked. Deliberately does **not** write `isOnline: false` on
    backgrounding (only on the rare case `dispose()` runs) — a user is
    considered online purely by whether `lastActive` is recent (see
    `presence_badge.dart`), so briefly backgrounding the app doesn't cause a
    flicker to "offline". This also means: someone who has never opened Fly at
    least once (even with their phone's internet on) can never show as
    online — there is no way around this on any app, not just Fly.
- `screens/presence_badge.dart` — shared `SparkleStarBadge` widget (a
  rotating/twinkling gold star, deliberately not the usual plain green dot)
  and the `isUserOnline(userData)` helper (`isOnline == true` **and**
  `lastActive` within the last 60 seconds) used by both the Chat list and
  Profile screens.
- `screens/pass_scanner_screen.dart` **(7 Nov 2026)** — Fly's own QR
  scanner (`mobile_scanner`): scans a Fly Pass (camera or a gallery
  picture) and opens that profile. Opened from the scan icon on my pass
  and from the share sheet.
- `screens/sky_pass.dart` **(7 Nov 2026)** — Sky Pass profile header:
  `SkyBackdrop`, `SkyClockChip`, `ThoughtCloud`, `FlyPassCard`,
  `SkyPassHeader`, `skyPhaseFor` / `skyTimeFor(offsetMinutes)` (dawn
  05-10, day 10-16, evening 16-19, night 19-05), `flySeatFor` /
  `flyCodeFor` (from the uid), `saveMyTimezoneOffset` (users.tzOffsetMin),
  `WeatherService` (real weather on MY profile only, Worker POST
  /weather, MET Norway; dev: long-press the sky chip to cycle weathers).
  Phase 2: real QR = `AppConfig.profileLink(uid)` (tap = `showBigFlyQr`),
  `showFlyPassShareSheet` (Share / Save the pass as a PNG).
  Phase 3: also the header of public_profile_screen.dart (owner's sky
  via `offsetMinutes`, no weather, `FlyPassCard(online:)`).
- `screens/settings_screen.dart` — small settings hub (Account status,
  Blocked accounts, Child safety, **Log out** since 7 Nov 2026 and,
  since Sep 2026, "Copyright & Sounds"; since 15 Nov 2026 "Open-source
  licenses" -> `screens/open_source_licenses.dart`, see the 15 Nov 2026
  entry at the top); a natural place to add future settings instead of piling
  onto `profile_screen.dart`'s 3-dot menu). Opened via a gear icon in
  `profile_screen.dart`'s AppBar.
- `screens/blocked_users_screen.dart` — lists everyone the current user has
  blocked (reads `users/{myId}/blocked`), each with an **Unblock** button.
  The actual "Block user" action lives in `public_profile_screen.dart` (a
  profile's 3-dot menu) and in a similar spot inside `home_screen.dart` (a
  video's "More" menu) — both write into the same
  `users/{myId}/blocked/{blockedUserId}` subcollection, which
  `home_screen.dart`'s feed queries already read to filter out blocked users'
  posts. **(30 Sep 2026)** Blocking is now two-way and complete — see
  `block_service.dart` below; unblocking here goes through
  `BlockService.unblock`.
- `screens/home/home_fx_widgets.dart` — **(9 Oct 2026, home split step 1)** a `part of '../home_screen.dart'` file holding the purely visual /
  animation widgets moved out of home*screen.dart unchanged:
  `_OrbitRingPainter`, `_NotificationBell`, `_FirstFrameCover`,
  `_FlyActionGlow`, `_FlyCommentIcon`/`_FlyCommentPainter`,
  `_FlySwooshShareIcon`/`_FlySwooshSharePainter`, `_CommentBubbleIcon`/
  `_FacebookCommentPainter`, `_FlyingEmoji` + `_FlyingEmojiWidget`,
  `_AnimatedEmoji`, `_PopInEmoji`, `_PopInLikeBadge`, `_CommentSpotlight`.
  Because it is a `part`, these stay library-private (`*`) and are used
by home_screen.dart exactly as before. Split pattern for later steps:
new file under `screens/home/`starting with`part of
  '../home_screen.dart';`, one `part 'home/<file>.dart';` line in
  home_screen.dart, move classes as-is (no renames), analyze, then test
  every moved widget in Fly Dev before committing.
- `screens/home/home_comments.dart` — **(10 Oct 2026, home split step 2)**
  `part of '../home_screen.dart'`: the comments bottom sheet
  (`_CommentsSheet` - list, composer, replies, reactions, hide / delete /
  report options, notification spotlight, `_sendComment` +
  `_moderateAfterPost` which writes the video owner's `comment`
  notification), `_CommentTile`, `_ReplyTile`, `_ReactionSummary`,
  `_HiddenCommentTag`, and the hidden-comment helpers
  `_isCommentVisibleTo` / `_visibleCommentCount`. Replies live in
  `posts/{id}/comments/{cid}/replies`; anyone signed in can reply.
  **11 Oct 2026 (confirmed on two phones) - TikTok/Facebook-style
  comments:** header "N comments" (a `ValueNotifier`, set post-frame) +
  close ✕; rows = avatar, grey name (+ gradient **Creator** pill for the
  video owner), white text, "2h Reply" + a Facebook-style emoji chip
  (`_EmojiChip`, only when there's more than plain hearts); a heart on
  the right (`_CommentLikeButton`: tap = ❤️ / take back, long-press =
  emoji picker; pop + haptic); replies under "── View N replies ⌄" /
  "── Hide ⌃" (`_RepliesToggle`); tap name/avatar/@mention → profile;
  quick-emoji bar + my avatar by the composer, send button lights up in
  the Fly gradient only with text; `_EmptyComments`, `_CommentAvatar`,
  `_commentTimeAgo`. `_ReactionSummary` is gone.
- `screens/home/home_post_info.dart` — **(13 Oct 2026, home split step 3)**
  `part of '../home_screen.dart'`: `_CaptionWithHashtags` (caption with
  tappable #hashtags + translate), `HashtagScreen` (public - other files
  still get it from `import 'home_screen.dart'`) and `_OwnerInfo` (owner
  photo / name / follow button). Moved unchanged.
- `screens/home/home_notification_post.dart` — **(13 Oct 2026, home split
  step 4)** `part of '../home_screen.dart'`: `PostFromNotificationScreen`
  (public, still imported via `home_screen.dart`). Types: `comment`,
  `reaction`, `reply`, and (13 Oct 2026) `comment_reaction` - treated
  like a reply (comments open, `highlightCommentId` spotlight); extra
  param `commentText` for its banner.
- `screens/home/home_video_post.dart` — **(15 Oct 2026, home split step
  6)** `part of '../home_screen.dart'`: `_VideoPostItem` and
  `_VideoPostItemState` - the video post every feed shows (player +
  preload cache, tap / double-tap / long-press, like & reaction picker,
  comments / share / save / repost / download, owner info + caption,
  follow, report / block, text overlays and filters). Double-tap like
  (15 Oct 2026): `onDoubleTapDown` stores `_doubleTapPos`,
  `_onDoubleTapLike` adds a `_tapHearts` record and calls
  `_setReaction('like')` only if I have no reaction; `_DoubleTapHeart`
  (bottom of the file) is the 0.8s spring/fade heart. Next refactor
  idea: split the State itself (share sheet, download, overlays) -
  needs extensions or helper widgets, a part file can't split a class.
- `screens/home/home_feeds.dart` — **(13 Oct 2026, home split step 5)**
  `part of '../home_screen.dart'`: `FullScreenVideoScreen`,
  `ShortsScreen` (+ `_FeedSlots`, `_ShortsShelfPage`, `_ShortsShelfCard`,
  `_FeedItem`), `UserVideoFeedScreen`, `SavedVideosFeedScreen`,
  `SingleVideoScreen` - the screens that page through `_VideoPostItem`s.
  Each has a round ← `_backButton` top-left (FullScreenVideoScreen's
  added 14 Oct 2026).
  Public ones are still imported via `home_screen.dart`. Moved unchanged.
  **Reply to a reply:** every `_ReplyTile` has a Reply button; the new
  reply stays in the same comment's `replies` (one level, like
  Facebook/TikTok) with `replyToUserId` / `replyToName`, shown as a blue
  "@Name" in front of the text.
  **Reply notifications:** after moderation passes, `_notifyReply`
  writes a `reply` notification (fields `replyKind` 'you' | 'video',
  `commentId`, `postId`, `text`, from\*) to at most 3 people, each once:
  the person answered and the thread's comment author ('you' -
  "replied to your comment") and the video owner ('video' - "replied to
  a comment on your video"); never yourself, never blocked either way.
  No rules change (fits `fromId == auth.uid`). Opening it →
  `PostFromNotificationScreen(type: 'reply', commentId)` →
  `_VideoPostItem.highlightCommentId` → the sheet spotlights that
  comment and opens its replies.
- `screens/home_screen.dart` — the main video feed (very large file; several
  screens live here as separate classes rather than separate files — always
  check here first before assuming a screen doesn't exist; since 9 Oct
  2026 also check `screens/home/` for its `part` files):
  - `HomeScreen` / `_HomeScreenState` — the main vertical feed.
  - `FullScreenVideoScreen` — opened by tapping a Home video; a dedicated
    `PageView` host with its own explicit `_activeIndex`
    (`ValueNotifier<int>`) coordinating which page is active, and an
    `isActive` parameter on `_VideoPostItem` (default `true`, so
    Home/other screens that never pass it are unaffected) gating autoplay
    and reusing the existing `_pauseForNavigation`/`_resumeAfterNavigation`
    methods on activation changes. This explicit coordination was added as
    architecture hygiene (Design A from a prior investigation) — it is
    **not** what fixed the ghost/duplicate-UI bug (Impeller was); don't
    assume touching this area fixes rendering bugs.
  - `SingleVideoScreen`, `UserVideoFeedScreen`, `ShortsScreen` — other
    `_VideoPostItem`-reusing viewers (repost detail, one user's post grid
    viewer, a shorts-shelf, respectively). **(Sep 2026)**
    `SavedVideosFeedScreen` — the same kind of viewer for the Saved grid;
    takes the already-loaded post docs + `initialIndex` instead of running
    its own query.
  - `_toggleSave()` writes/deletes **two docs in one batch**:
    `posts/{postId}/saves/{uid}` (the count on the video) and
    `users/{uid}/saved/{postId}` (the private Saved list).
  - `_VideoPostItem` — the shared per-video Stack: Smart-Fit video sizing
    (cover vs. letterbox based on aspect-ratio mismatch), caption panel,
    OwnerInfo, Like/Comment/Share/Save/More action dock (or a compact
    horizontal row for reposts), sound/view-count row, the "Fly Frame"
    cinematic top/bottom gradient bands, reaction picker, flying-emoji
    animation, report/block entry point, hashtag handling, translation.
    **Playback lifecycle (29 Sep 2026, confirmed on Ko's phone):** - Pause/resume tracks two separate "away" reasons, `_routeCovered`
    (didPushNext/didPopNext) and `_appBackgrounded` (lifecycle). Only the
    FIRST away-reason records `_wasPlayingBeforeLeaving`. Bug it fixed:
    the phone's Home button fires inactive → hidden → paused in a row;
    the 2nd event overwrote the flag with false, so returning via
    Recents left the Home video black and silent. - Returning to a video that was **paused on purpose**: `seekTo(same
position)` — Android drops the video surface in the background and a
    paused player never draws a new frame by itself (it came back black). - `_FirstFrameCover`: thumbnail until the first frame shows, spinner
    while (re)buffering — a ValueListenableBuilder on the controller, so
    only it rebuilds. - Stall watchdog (`_startStallWatchdog`, 8s): playback requested but
    the position never moved → `_reloadAt(position, autoPlay:)` rebuilds
    the controller at the same spot (max 2 tries, then "Couldn't load").
    Also used after resuming. A dead player on resume is rebuilt too. - The layout rebuilds when `controller.value.size` changes (HLS can
    report 0x0 at initialize and the real size a moment later).
    **Comments sheet (`_CommentsSheet`, 28 Sep 2026, confirmed on phones):** - **Instant send:** since 21 Oct 2026 `ModerationService.checkText`
    (on-device list + the Worker's `/moderate-text`, ~0.2 s, `_sending`
    ValueNotifier spinner on the send button) runs before posting; the
    comment is then written at once with a locally generated doc
    id (input clears immediately, profile is pre-fetched in initState).
    The moderation-server check (`fly-moderation.onrender.com`, free
    Render — up to ~50s cold start, which is what made sending feel
    slow) now runs in the background **after** posting
    (`_moderateAfterPost`); if flagged, the comment is deleted again and
    the author told. The owner's notification is only sent after the
    check passes. Don't move moderation back in front of the write. - The comments stream and each tile's replies stream are built once
    (initState / `late final`), and tiles are keyed by doc id — the old
    in-`build()` stream flashed a spinner on every send. - **Long-press menu** (`_showCommentOptions`, comments and replies):
    author → Delete; video owner → Hide/Unhide + Delete (others'
    comments); anyone else → Report. Delete has a confirm dialog. - **Hide:** `hidden: true` (+ `hiddenAt`) on the comment/reply, set only
    by the video owner. `_isCommentVisibleTo()` shows it to the owner
    (dimmed, "Hidden" tag) and to its author (normally, like Facebook —
    not told), and filters it out for everyone else. Comment counts use
    `_visibleCommentCount()` (hidden not counted). It's a client-side
    filter — the doc is still readable via the API.
    **Action dock look (28 Sep 2026, approved by Ko):** Facebook-Reels
    style — Comment (`_FlyCommentIcon`) is a white outline oval speech
    bubble with **three white dots inside** (Ko's must-keep detail), Share
    (`_FlySwooshShareIcon`, name kept from the old paper-plane) is a white
    outline forward arrow; both 28px with a soft black shadow, no gradient.
    Compact spacing: 46x40 tap boxes, count 2px under each icon
    (`_countLabel`), 6px between buttons. 12px gaps + 46px-tall boxes were
    tried and rejected as too spread out.
    Accepts `onTapToExpand` (only Home passes this — its absence is how the
    code tells "already fullscreen" contexts apart from Home) and `isActive`.
    `_initializeVideo()` here is also where the network-aware timeout/retry
    UI ("Couldn't load - tap to retry", `_hasError` flag) and the
    Cloudinary-only disk-cache logic (see `video_disk_cache.dart` above)
    live — both apply per-instance, so the _same_ video can hit disk cache
    in one `_VideoPostItem` instance (e.g. Home) and not another (e.g.
    `FullScreenVideoScreen`) depending on timing; this is expected, not a
    bug, for Cloudinary posts, and moot for Bunny posts (cache skipped
    entirely). **(Sep 2026)** `_initializeVideo()` first checks
    `LocalVideoCache` (uploader's own fresh video → play the local file),
    and on a failed load of a Bunny post under 30 minutes old shows
    "Processing video..." with a 5s auto-retry (`_isProcessing`,
    `_processingRetryTimer`, cancelled in `dispose()`) instead of the error.
    The two Home feed streams drop not-yet-ready videos via
    `isVideoVisibleTo()`.
  - `_FeedSlots` / `_FeedItem` — feed ordering/pagination helpers, including
    periodic "Shorts shelf" slots inserted into the display sequence.
  - `VideoPreloadCache` lives in its own file (see below) but is used
    extensively from here for neighbor-video preloading — the preload
    window is next-2/prev-1 (not just next-1) across all 5 feed screens
    (Home, FullScreenVideoScreen, ShortsScreen, UserVideoFeedScreen,
    SingleVideoScreen), for smoother fast-swipe playback.
- `screens/video_preload_cache.dart` — static, URL-keyed cache used by
  `home_screen.dart` to preload upcoming videos' controllers ahead of a
  swipe (next-2/prev-1 window). Has its own 12s init timeout so a stuck
  preload can't permanently block that URL from being retried. Only
  preloads **neighbors**, never the currently-displayed video.
- `screens/media_utils.dart` — small, pure (non-Flutter-widget) string/URL
  helper functions: `playableVideoUrl()` (network-aware Cloudinary quality
  transform; passes Bunny URLs through unchanged) and `cloudinaryThumbUrl()`
  (Cloudinary still-frame URL, or Bunny's sibling `thumbnail.jpg` path — see
  §3). Keep pure utilities here rather than in a screen file; don't add
  widgets to this file.
- `screens/post_upload_manager.dart` — background posting (18 Oct 2026):
  `PostJob`, `PostUploadManager` singleton (trim, compress, upload,
  moderation, Firestore write) and the `PostUploadPill` drawn by
  `main_navigation_screen.dart`.
- `screens/upload_screen.dart` — upload flow. First a chooser (📱 Short =
  full-screen vertical / ▶️ Video = landscape), then pick + trim + effects +
  caption + upload to **Bunny Stream** (see §3 for the exact mechanism and
  the Borrowed-Sound limitation), writing `videoType` ('short'/'long') to
  the post. Speed/color-filter/text-overlays are picked via
  `video_effects_screen.dart`/`text_overlay_style.dart` and saved as plain
  Firestore fields (`videoSpeed`/`filterType`/`textOverlays`) - they are
  **not** baked into the video file itself; `home_screen.dart`'s
  `_VideoPostItem` re-applies them live at watch time (a `ColorFiltered`
  wrapper + positioned overlay widgets + `setPlaybackSpeed`), and
  `story_screen.dart`'s viewer does the same for story videos. The video is
  physically trimmed to the selected range (see §3's Trim note) and
  client-side compressed, then uploaded via `video_upload_service.dart`
  (see §3 for compression, size-based timeout, 95 MB cap). Network-aware:
  fails fast with a friendly message if offline before starting, does one
  quiet auto-retry (3s delay) on a network error
  (`VideoUploadException.isNetworkIssue`) before giving up. Since 18 Oct 2026
  the Post button only runs the quick checks and hands the job to
  `post_upload_manager.dart` (background posting + "Posting... %" pill, see
  the 18 Oct note at the top); it no longer shows a progress bar here. Writes `bunnyVideoId`/`videoReady: false`, registers
  the local file with `LocalVideoCache`, and shows the "Let others use my
  sound" rights checkbox (only when no borrowed sound is picked).
- `screens/trim_editor_screen.dart` — video trim UI (video_editor). Every
  picked video (camera or gallery) is unconditionally routed through here.
  Takes an optional `maxDurationSeconds` (default 90; stories pass 15 - see
  §3) that caps how large a range can be selected.
- `screens/video_effects_screen.dart` — speed/color-filter/text-overlay
  picker, used by both `upload_screen.dart` and (for videos only)
  `story_screen.dart`. Returns a `VideoEffectsResult` (plus `music` and
  `shareSound` when opened with `enableMusic: true`, which only stories do).
  Also home of the **`TextOverlayData`** model, `kVideoFilterMatrices`, the
  Klipy sticker search, and two top-level pickers shared with
  `photo_effects_screen.dart`: `showTextOverlayDialog()` and
  `showOverlayStickerPicker()`.
- `screens/photo_effects_screen.dart` **(Sep 2026)** — photo-story editor:
  filter strip, text overlays, stickers, music. Returns
  `PhotoEffectsResult {filterType, textOverlays, aspectRatio, music}`.
- `screens/story_music.dart` **(Sep 2026)** — `StoryMusicSelection`,
  `pickStoryMusic()` (library + 15s window), `StoryMusicPlayer` (loops one
  window of a sound; load tokens stop a superseded load from playing), and
  the "♪ Title · Owner" `StoryMusicChip`.
- `screens/sound_moderation.dart` **(Sep 2026)** — copyright safeguards:
  rights checkbox, report sheet, auto-hide threshold, owner remove,
  `isSoundHidden`/`isSoundPlayable`, and `CopyrightPolicyScreen` (§3).
- `screens/video_upload_service.dart` **(Sep 2026)** — shared video
  compress + upload (`compressVideoForUpload`, `uploadVideoToBunny`,
  `VideoUploadException`) and the readiness helpers
  (`newVideoReadinessFields`, `syncVideoReady`, `isVideoVisibleTo`).
- `screens/local_video_cache.dart` **(Sep 2026)** — in-memory videoUrl →
  local file map for instant playback of the uploader's own new video.
- `screens/text_overlay_style.dart` — overlay style presets and
  `AnimatedOverlayText`, the actual widget that renders one overlay
  (background/shadow/neon/impact/gradient styles, looping entrance/exit
  animations) - shared by the upload preview, `home_screen.dart`'s feed
  playback, and `story_screen.dart`'s story viewer.
- `screens/content_filter.dart` — on-device word filter, the instant /
  offline first step of text moderation (21 Oct 2026 rewrite: per-word
  English, Burmese with syllable boundary + allow list, Telegram/WhatsApp
  links). Keep it short; the Worker's lists are the real ones.
- `screens/terms_consent.dart` **(21 Oct 2026)** — Terms of Use
  consent: `kTermsVersion`, the public page URLs (`kTermsUrl`,
  `kCommunityGuidelinesUrl`, `kPrivacyUrl`), `openFlyWebPage`,
  `termsAcceptedFields()`, `TermsConsent.ensureAccepted` and the one-time
  `TermsConsentScreen`. Raise `kTermsVersion` (and "Version" on /terms)
  only when everyone must agree again.
- `screens/post_audience.dart` **(24 Oct 2026)** — "Who can watch":
  `PostAudience` enum, `audienceOf`, `canSeeAudience`, the picker sheet /
  tile and `AudienceBadge`. `isVideoVisibleTo` (video_upload_service
  .dart) calls `canSeeAudience`.
- `screens/circle_posts.dart` **(25 Oct 2026)** — `CirclePostsFeed`: the
  Home feed's "my circle" posts (mine + friends'/followed accounts'
  non-public ones), merged with the Everyone query in home_screen.dart.
- `following_service.dart` (lib/, **24 Oct 2026**) — `FollowingService`:
  who I follow, app-wide (like FriendService).
- `screens/moderation_service.dart` **(21-22 Oct 2026)** —
  `ModerationService.checkText(text, ModerationKind)` -> `ModerationResult`
  (`ok`, friendly English `message`, `retryable`). ContentFilter first,
  then Worker `POST /moderate-text`; text fails OPEN on network errors.
  Pictures: `checkVideo(file, startMs, endMs)` (a frame every 2 s, 6-16)
  and `checkImage(bytes)` -> Worker `POST /moderate-image`; pictures fail
  CLOSED (`unchecked`). Kinds: name, skyNote, caption, comment,
  liveComment, liveTitle, video, photo.
- `screens/profile_screen.dart` — own profile. Since 7 Nov 2026 the header
  is the **Sky Pass** (`sky_pass.dart`: live sky by the phone's time, Sky
  Note as a cloud, glass Fly Pass with photo, name, Flying since, Posts /
  Followers / Following, seat + flight code, Edit pill; no email shown),
  then the video grid (tap = open viewer,
  long-press = delete own post), TikTok-style view count on each thumbnail.
  AppBar (sky-coloured) has Wallet, **Saved** (bookmark icon), a
  **Settings** gear icon (Log out moved into Settings on 7 Nov 2026) (→ `settings_screen.dart`), and a 3-dot menu
  (**Delete account** — has a confirmation dialog + password
  re-authentication). Also contains `EditProfileScreen` (edit name + profile
  photo via Camera or Gallery → uploads to **Bunny Storage**, see §3).
  Also has two profile extras:
  - **Sky Note** — a short (60-char) thought in a drifting cloud-shaped
    bubble near the profile photo, auto-expiring after 24 hours (fields
    `skyNoteText`, `skyNoteCreatedAt` on the user doc; also shown on
    `public_profile_screen.dart`). A deliberately different take on
    Facebook's permanent "feeling" tag.
  - **Fly Memories** — an "on this day" recap card of the user's own past
    posts.
- `screens/saved_videos_screen.dart` **(Sep 2026)** — "Saved": the
  signed-in user's bookmarked videos, newest first, as a 3-column grid.
  Streams `users/{me}/saved` (ordered by `savedAt`), then fetches the real
  post docs in `whereIn` chunks of 10 (so deleted posts drop out and
  captions/effects are current). Tap → `SavedVideosFeedScreen`; long-press
  → confirm → unsave (`_removeFromSaved`, 23 Nov 2026: deletes both docs
  + post `saveCount` -1 in one batch, falls back to the docs alone if the
  post is gone). Opened from the bookmark icon in
  `profile_screen.dart`'s AppBar. Saves made before this build aren't in
  the list (only `posts/*/saves` had them) — re-save to show them.
- `screens/public_profile_screen.dart` — another user's profile (since
  Friends step 3 the Message/call row sits in a `ListenableBuilder` on
  `FriendService.friends`+`loaded`: non-friends see `_FriendsOnlyHint`, a
  🔒 gradient pill, instead): photo
  (with the sparkle-star online badge), name, stats, buttons in two rows
  (4 Oct 2026): **[Add Friend] [Follow]** then **[Message] [📞] [🎥]**.
  `_FriendButton` (stateful, Fly gradient while it's an action for you -
  Add Friend / Respond - grey for Requested ✨ / Friends ✓; spring press
  scale + haptic + elastic AnimatedSwitcher; every undo - Cancel request,
  Delete request, Unfriend (+ confirm dialog) - goes through a bottom
  sheet), video grid, and a 3-dot menu with **Block user**
  (`_confirmBlockUser`, writes `users/{myId}/blocked/{blockedUserId}`).
- `screens/story_screen.dart` — Stories (Friends step 3: `_replyBar()`
  shows `_friendsOnlyReplyHint` instead of `_replyInputRow` when the
  story's owner isn't my friend; quick reactions stay open to everyone).
  Facebook-style story cards bar,
  add-story flow (photo → Bunny Storage, video → Bunny Stream with a 15s
  trim cap and the same speed/filter/text-overlay effects step as feed
  posts - see §3) → 14-hour expiry, full-screen viewer with segmented
  progress bars + auto-advance (applying those same effects live - see §3),
  a delete button for the story's own owner, floating reactions that rise
  up, and a "See who reacted" list for the story owner. **(Sep 2026)**
  Photo stories go through `PhotoEffectsScreen`; both kinds can have music;
  video stories use `video_upload_service.dart` (now compressed), are
  hidden from others until `videoReady`, and play from the local file for
  their poster.
  **Stories bar redesign (29 Sep 2026, approved by Ko — "like Facebook but
  cooler"):** `StoriesBar` (now a StatefulWidget, stream built once) shows
  tall rounded **cards** (104×166, `_kStoryCard*` consts) instead of the
  old round avatars. Each `_StoryCard` uses the person's LATEST story as
  its background (`_storyPreviewUrl`: the photo, or the video's Bunny
  thumbnail — never run a Bunny _image_ URL through `cloudinaryThumbUrl`),
  keeps Fly's segmented gradient ring on the corner avatar (one segment per
  story), a glass age chip ("5m"/"3h", `_storyAgeLabel`), ▶/♪ badges for
  video/music stories, a pink→purple gradient frame with glow
  (`_StoryCardFrame`) and a press "squish" (`_PressableScale`).
  `_CreateStoryCard` is Facebook-style: own photo on top, dark "Create
  story" panel below, gradient "+" on the seam. My own stories come right
  after it. Bar height stays 182 so the Home header doesn't move.
  **Story viewer redesign (30 Sep 2026, confirmed on phones):**
  `StoryViewerScreen(groups:, initialGroup:)` now takes ALL people's
  stories (one list per person, same order as the bar) in a horizontal
  `PageView` with a **3D cube turn** between people (AnimatedBuilder on the
  PageController, rotateY around the shared edge + darkening). Each page
  is a `_UserStoriesPage`; only the page on screen (`isActive`) loads and
  plays — neighbours show a still preview (`_videoPlaceholder`), and a
  page that's swiped back to after finishing replays its last story.
  When a person's stories end it moves to the next person
  (`onFinished`), tapping left on their first story goes to the previous
  person (`onBeforeFirst`). Press-and-hold pauses and fades all UI out;
  swipe down closes. Header shows name + `_storyAgeLabel`. Non-owners get
  the emoji row + a **"Send message to NAME..." reply box** (pauses while
  typing; Scaffold `resizeToAvoidBottomInset: false`, the bar lifts by
  viewInsets) — `_sendReply` writes a normal `chats/{chatId}/messages`
  text message (same fields/chat-list update/notification as
  chat_screen.dart) plus `storyId` + `storyThumb`; `chat_screen.dart`
  shows such messages with a small story preview ("Replied to your
  story"). Owners get "See who reacted" + delete instead. No rules change
  (chat rules already allow it).
- `screens/chat_screen.dart` — the Messages list (`ChatScreen`) +
  `ChatThreadScreen` (text / image / voice messages, typing/recording
  indicators, read receipts, call buttons; each message's "Sent"/"Seen"
  row shows "Sending..." while `metadata.hasPendingWrites` — see §3).
  **Friends only (4 Oct 2026):** `ChatThreadScreen` has `_isFriend` /
  `_friendsKnown` / `_canTalk` (listens to `FriendService.friends/
incoming/loaded`); not friends → `_notFriendsBanner()` (Fly-gradient
  glass card with Add Friend / Cancel request / Confirm, using
  `watchSentRequest` built in initState) replaces the input, call buttons
  hidden, `_startVideoCall` returns early; while the friends list is still
  loading an empty 64px box stands in so nothing flashes.
  **The Messages list (rewritten 4 Oct 2026, Friends step 4 /
  scale-proofing a, confirmed):**
  - ONE query: `chats` where `participants` array-contains me (built in
    initState). `_entriesFrom()` turns docs into `_ChatEntry` (other uid,
    `lastMessage`, `lastSenderId`, newest of `lastMessageAt` /
    `lastCallAt`; a pending write counts as "now"), drops blocked people,
    sorts newest first. **No more `users` collection stream.**
  - `_ProfileCache`: one live `users/{uid}` listener per person, created
    lazily when a row/avatar needs it (`of(uid)` → ValueNotifier), all
    cancelled in dispose. Rows use `ValueListenableBuilder`, so a presence
    heartbeat rebuilds only that row (no flicker).
  - `_ChatRow`: `_ChatAvatar` (gradient ring + sparkle when online), name,
    preview ("You: …" when mine, "📞 Call" when the newest thing was a
    call) · `_chatTime()` ("now", "5m", "14:32", "Yesterday", "Mon",
    "4/10"); tap → thread, avatar → profile; `_PressScale` spring.
  - `_OnlineNowStrip`: my FRIENDS who are online (first
    `_kOnlineCheckLimit` = 60 friends watched), hidden when nobody is
    online or while searching; tap → thread.
  - "Suggested" (`_SectionHeader` + `_SuggestedRow`): friends with no chat
    yet (max `_kSuggestedLimit` = 20) with a gradient "Say hi 👋" chip →
    thread.
  - Search ("Search chats") filters chats + suggestions by name once that
    profile has loaded. Empty / no-match / error states use
    `_MessagesEmptyState`.
  - AppBar: `_FriendRequestsAction` (people icon + request count badge).
  - Known nit: `_ProfileCache.of()` has an unnecessary `as` cast
    (analyzer `unnecessary_cast` warning at ~line 104) - harmless, remove
    next time this file is edited.
  - **Unread (4 Oct 2026, confirmed):** `_ChatEntry.unread` =
    `chats/{id}.unread.<me>`; unread (and not mine) → `_ChatRow` bold
    name + white bold preview + pink time + elastic gradient count pill
    (`9+`). Increments: `_afterSend` merges `unread: {other:
increment(1)}` (story_screen.dart's `_sendReply` too). Reset:
    `ChatThreadScreen._markChatRead()` (reads the chat doc, updates
    `unread.<me>: 0` only if >0) - called in initState and after
    `_markMessagesAsSeen` marks anything seen. Chats from before this
    have no counts (never bold). The bottom-bar Chat icon shows the
    total (see main_navigation_screen.dart's `_unreadTotal`).
  - Photos and voice notes upload to Bunny Storage (see §3, 1 Oct 2026).
- `ChatThreadScreen` status + reactions **(1 Oct 2026, confirmed)**:
  - Messages are created with `seen: false, delivered: false`; opening the
    chat sets `seen` + `delivered`. `_DeliveryStatus` shows under my
    **newest** message only (plus any still pending): Sending... (hollow
    circle, `hasPendingWrites`) → Sent (outlined tick) → Delivered (filled
    blue tick) → Seen (their tiny photo).
  - Long-press any message → `_showMessageActions`: `_ReactionBar`
    (👍 ❤️ 😆 😮 😢 😡, `_kMessageReactions`, hidden when blocked) + Copy
    (text) / Unsend (mine, the old `_deleteMessage`). Stored as
    `reactions: {<uid>: emoji}` via `update({'reactions.<uid>': ...})`;
    picking the same one again removes it. `_ReactedBubble` draws the pill
    on the bubble corner (count when >1); tapping it opens
    `_showReactionDetails` (tap my row to remove). Reacting to their
    message adds a "Reacted 😆 to your message" notification
    (`_notifyOther`, shared with `_afterSend`).
- `screens/video_call_screen.dart`, `screens/incoming_call_screen.dart`,
  `call_kit_service.dart`, `screens/call_push_service.dart`,
  `active_call.dart` — LiveKit calls (voice/video via a shared
  `_startVideoCall({required bool withCamera})`), CallKit-style incoming-call
  UI/push (FCM data message → `showWhenLocked`/`turnScreenOn` so the ringing
  screen surfaces over a locked screen; `requestDismissKeyguard()` lets a
  swipe-only/no-lock phone go straight into the call — a phone with an actual
  PIN/pattern/password still requires it, which is an OS guarantee no app can
  bypass), the caller-only ring-back tone and the speaker-toggle fix (both
  §3), `CallForegroundService.kt` (see §3), Picture-in-Picture on leaving Fly
  mid-call, and a shared drawing overlay. `kTokenServerUrl` (the Worker
  URL) is defined here as a top-level `const` and imported with a `show`
  clause elsewhere; the old `kAppSharedSecret` was removed in Sep 2026 (see
  `worker_auth.dart`). See §3 for the two known, not-yet-fixed call bugs.
- `screens/worker_auth.dart` **(Sep 2026)** — `workerAuthHeaders()`: the
  signed-in user's Firebase ID token as an `Authorization` header, used by
  every Worker call (calls, live, call push, video/image uploads).
- `screens/live_screen.dart` — live streaming (LiveKit broadcaster/viewer,
  `GoLiveScreen`): live comments, tap/long-press quick reactions
  (❤️😂😮👏🔥) with flying animation, viewer count, gift button + flying
  gift banners + coin badge. Host-only **Reaction Pulse** bar
  (`ReactionPulseBar`, a small bar chart of recent reaction activity).
  **Timeline Highlights**: in `_endLive()`, before marking the stream
  ended, it scans the reaction history for the 30-second window with the
  most reactions and shows the host a "biggest moment" recap. Ended lives
  are kept (not deleted) as a grayed "ENDED" recap card with the comment
  thread — there is no video replay (that would need paid LiveKit Egress +
  a backend).
- `screens/gifting.dart` — **cosmetic-only** virtual gifting: `GiftItem`
  catalog, `CoinService`, `GiftPickerSheet`, `CoinBalanceBadge`,
  `TopSupportersSheet`, flying gift animation. Coins are earned free
  (daily login, follow, share/repost, watching to the end); **no real-money
  purchase and no cash-out** — deliberately deferred until legal advice.
- `screens/wallet_screen.dart` — coin balance, "how to earn" list, gifts
  received (`liveStreams/{uid}/gifts`), and a disabled "Withdraw to cash"
  placeholder. Opened from the 🪙 icon in `profile_screen.dart`'s AppBar.
  Also the **Push notifications** diagnostics card (12 Oct 2026): shown
  in Fly Dev; hidden in prod until a long-press on the balance card.
- `screens/sound_screen.dart`, `screens/sounds_library_screen.dart`,
  `screens/sound_sync_sheet.dart` — a sound's page (videos using it, "Use
  this sound", report/remove), the browsable/searchable library (hides
  removed/over-reported sounds), and the "choose part of the song" sheet.
- `search_history.dart` **(4 Oct 2026, confirmed)** — recent searches.
  `SearchHistory.instance.items` (ValueNotifier, newest first, max 20) of
  `SearchHistoryItem` - `text` (words) or `user` (id/name/photo at the
  time). Stored with the account in ONE doc
  `users/{uid}/private/searchHistory {items, updatedAt}` (1 read when
  Search opens, 1 write per change, nothing written if the order didn't
  change) and copied to SharedPreferences (`fly_search_history_<uid>`)
  so it shows instantly / offline. `load()` once per app run per account;
  `addText`, `addUser` (move to top, de-duplicated), `remove`, `clear`.
- `screens/search_screen.dart` — Search. Empty box → `_SearchHome`
  (no video grid since 4 Oct 2026, Ko's request; two ValueListenable-
  Builders - history + trending): "Recent" + "Clear all"
  (confirm dialog), `_RecentRow` - account = gradient-ring photo + name +
  "Account" → profile; words = 🕐 (or # for hashtags) → searches again;
  ✕ or swipe left removes. History is saved on keyboard search/submit,
  opening an account from results (`addUser`) or opening a video
  (`addText(query)`) - not on every keystroke. (The old discover grid of
  the 60 newest posts is gone.) Typing is debounced 350 ms (`_typed` vs
  `_query`); `_SearchResults` is keyed by the query and creates its
  Future ONCE in initState (`SearchService.search`), showing Accounts
  (gradient ring + sparkle) and a Videos grid; `_SearchMessage` for
  no-results / errors with Try again. (4 Oct 2026; before, it streamed
  200 users + 300 posts and filtered on the phone.) Below Recent:
  "Trending on Fly" (🔥 gradient header, `_TrendingRow` = rank - top 3
  pink - + word + trending-up arrow; tap → `_searchNow`). `_searchNow`
  (keyboard search / recent / trending tap) and opening a video from
  results call `SearchService.logSearch` (5 Oct 2026). Empty state only
  when both Recent and Trending are empty.
- `screens/translation_service.dart` — caption translation.
- `screens/face_filter_camera_screen.dart` — AR face-filter camera capture.
- `screens/notifications_screen.dart` — notifications list. Rows are
  tappable (1 Oct 2026, confirmed): a message opens that chat, a follow
  or a `friend_accept` (4 Oct 2026, pink icon) opens that person's
  profile, a `friend_request` opens `FriendRequestsScreen`. Since 4 Oct
  2026 a still-pending `friend_request` row has inline Confirm / Delete
  (`_InlineFriendActions`, listens to `FriendService.incoming/friends`;
  answered → "Friends ✓" / "Request removed"), and friend request /
  accept rows show only the newest per person. **11 Oct 2026:** `reply`
  rows (purple ↩ badge, "replied to your comment: …" / "replied to a
  comment on your video: …"); several replies from the same person in
  the same thread collapse into the newest row with "(+N more)" (the
  list is now built as plain maps, `_more` = extra count). A comment/reaction/reply (they carry `postId`)
  opens `PostFromNotificationScreen` (home_screen.dart, fade+scale route)
  (`_openNotification`).
- `PostFromNotificationScreen` (in `home_screen.dart`, **1 Oct 2026,
  confirmed**) — reads `posts/{postId}` once (Future in a `late final`);
  while loading shows the notifier's photo in a Fly-gradient ring + their
  comment/reaction (not a bare spinner); deleted/hidden/not-ready post →
  "This video is no longer available". Plays one `_VideoPostItem` with
  new params: `openCommentsOnStart` + `highlightCommentFrom/Text`
  (comment) or `burstEmojiOnStart` (reaction: `_spawnReactionBurst`, 9
  flying emojis + light haptic), fired 700ms after mount. A glass
  (blurred) banner "X commented: …" / "X reacted 😆 …" slides in and hides
  after ~4s. `_CommentsSheet` got `highlightUserId/highlightText`: the
  matching comment (newest from that user, same text if possible) is
  wrapped in `_CommentSpotlight` — scrolls into view and a rotating
  pink→purple→blue sweep-gradient border glows ~3.5s, then fades.
- `notification_service.dart` — flutter*local*notifications wrapper;
  `registerAndSaveToken()` saves the device's `fcmToken` onto the user's
  Firestore doc. **Comment/reply push (12 Oct 2026, confirmed):**
  `showActivityNotification(...)` - channel `activity` "Comments &
  replies", one per post+sender (id from `act*<postId>\_<senderId>`),
  sender photo as `largeIcon`; tap → `pendingPost`ValueNotifier →
 `MainNavigationScreen.\_openPendingPost`→`PostFromNotificationScreen`  (commentId, replyKind). Diagnostics:`recordPushDebug`/`readPushDebug`  (SharedPreferences`push_debug`, last 10) and `notificationsEnabled()`,
  shown in Wallet → Push notifications. main.dart: the background handler
  and `FirebaseMessaging.onMessage` (`\_onPushWhileProcessAlive`, shows it
  unless Fly is in the foreground) handle `type: 'activity'`. The app side
  is `sendActivityPush(receiverId, notificationId)`in
 `call_push_service.dart`, called (unawaited) after each comment/reply
  notification `.add()`in`home_comments.dart`. **Friend notifications (4 Oct 2026, confirmed):**
  `showFriendNotification(kind, senderId, senderName, senderPhoto)`-
  channel`friend_requests`, one per person (id from `friend*<uid>`),
sender photo downloaded (4s timeout) as `largeIcon`, and for a request
two `AndroidNotificationAction`s `confirm`/`delete`
(`showsUserInterface: true`). Called from main.dart's background
handler for FCM `type` `friend_request`/`friend_accept`. Taps (and
button taps, via `actionId`) land in `pendingFriend`({kind, userId, name, action});`MainNavigationScreen.\_openPendingFriend`opens Friend Requests / the profile, or for a button runs`FriendService.accept/decline` first (snackbar; "no longer available"
  if it was already answered - the rules refuse it).

### Native Android (`android/app/src/main/`)

- `AndroidManifest.xml` — see the Impeller note above; also declares both
  foreground services and their `FOREGROUND_SERVICE_*` permissions.
- `kotlin/com/aungdev/fly/MainActivity.kt` — hosts the `fly/background`
  `MethodChannel` (`moveToBackground`, `setCallActive`/`clearCallActive`,
  `startPresenceService`/`stopPresenceService`), Picture-in-Picture handling,
  and `requestDismissKeyguard()`.
- `res/raw/keep.xml` **(12 Oct 2026)** — `tools:keep=
"@drawable/ic_notification,@raw/fly_ringtone"`. Release resource
  shrinking deletes resources only referenced by NAME from Dart/plugins;
  without this every local notification failed with `invalid_icon`. Any
  new drawable/raw used by name (notification icon, sound) must be added
  here. `res/raw/fly_ringtone.mp3` = call ringtone (`ringtonePath:
'fly_ringtone'` in call_kit_service.dart). `res/raw` must be a FOLDER
  (it was a text file by mistake until 12 Oct 2026).
- `kotlin/com/aungdev/fly/CallForegroundService.kt`,
  `PresenceForegroundService.kt` — see §3.
- `kotlin/com/aungdev/fly/BeautyLab.kt` + `BeautyRecorder.kt` **(14 Nov
  2026: moved here from `src/dev`, both flavors)** — the GPUPixel beauty
  camera (channel `fly/beauty_lab`, registered by `BeautyLabRegistrar` in
  `MainActivity.configureFlutterEngine`), used by
  `lib/screens/gpu_camera_screen.dart` (Record camera) and the dev-only
  `beauty_lab_screen.dart`. Needs `android/app/libs/gpupixel-release.aar`
  (`implementation(files(...))`) and the `com.pixpark.gpupixel.**` keep
  rule in `proguard-rules.pro`. There is NO `src/prod` code any more.

### Outside the Flutter repo

- **Cloudflare Worker** — **runs** in the Cloudflare dashboard (Workers &
  Pages → `livekit-token-worker` → Edit code → Deploy), but since Sep 2026 a
  copy of the deployed code is kept in this repo at
  **`cloudflare/livekit_token_worker.js`** (fetch it via the raw URL). It
  contains no secrets — all keys come from `env.*` Worker secrets:
  `LIVEKIT_API_KEY`, `LIVEKIT_API_SECRET`, `LIVEKIT_URL`,
  (`APP_SHARED_SECRET` - legacy, deleted 7 Oct 2026),
  `FIREBASE_PROJECT_ID` (also used to verify ID tokens), `FIREBASE_CLIENT_EMAIL`,
  `FIREBASE_PRIVATE_KEY_B64`, `BUNNY_LIBRARY_ID`, `BUNNY_API_KEY`,
  `BUNNY_STORAGE_ZONE`, `BUNNY_STORAGE_PASSWORD`, `BUNNY_WEBHOOK_TOKEN`.
  Deploying is manual: give Ko the full file to paste over everything and
  press Deploy, then have him commit the same file here so the copy doesn't
  drift. If in doubt whether the repo copy matches what's deployed, ask him.
- **`firestore.rules`** (repo root) — see §3; published by hand in the
  Firebase Console.
- **Bunny.net Stream dashboard** — Library ID 756617,
  `vz-a6ab9346-730.b-cdn.net`. Per-video status and **size** are visible
  here: "Processing" with **0 Bytes / 00:00:00** means the upload never
  arrived (it will never finish — delete it), whereas a real size means it's
  just still encoding. Webhook URL is configured under the library settings.
  Incidents: https://status.bunny.net.

_(If a path differs slightly, list the repo tree via the GitHub API or fetch the
directory to confirm before editing. Given how large `home_screen.dart` is,
always grep/search within it for a class name before assuming a "missing"
screen needs to be created from scratch — it may already exist there.)_

---

## 5. Firestore data model

- `users/{uid}`: { displayName, photoUrl, email, fcmToken, isOnline,
  lastActive, hasSeenOnboarding, sawSwipeHint, skyNoteText,
  skyNoteCreatedAt, tzOffsetMin } (+ coin fields, see Gifting/live below)
  - `tzOffsetMin` (7 Nov 2026): my UTC offset in minutes (e.g. 480 for
    Malaysia), written by main.dart `_ensureUserDoc` when it changes -
    for the Sky Pass (Phase 3: show a profile in its owner's sky).
  - `users/{uid}/followers/{id}`, `users/{uid}/following/{id}`: { createdAt }
  - `users/{uid}/notifications/{id}`: { type, text, fromId, fromName, fromPhoto,
    postId?, seen, createdAt }
  - `users/{uid}/private/searchHistory` (4 Oct 2026): { items: [ {type:
    'text', q} | {type: 'user', id, name, photo} ] (max 20, newest
    first), updatedAt } — rules: `private/{docId}` owner-only read/write.
    See `search_history.dart`.
  - `users/{uid}/saved/{postId}` (Sep 2026): { postId, ownerId, videoUrl,
    savedAt } — private Saved list; rules: owner-only read/write.
  - `users/{uid}/blocked/{blockedUserId}`: { createdAt } — who this user has
    blocked (listed/unblocked in `blocked_users_screen.dart`).
  - `users/{uid}/friendRequests/{fromId}`: { createdAt } (4 Oct 2026) — a
    pending request from fromId to uid, written by the sender (not to
    self, not between blocked people). Both can read; either can delete.
  - `users/{uid}/friends/{friendId}`: { createdAt } (4 Oct 2026) — written
    in pairs by whoever accepts, only while the request exists (rules
    helper `friendRequestExists`, checked before the batch); either friend
    can delete both. Readable by any signed-in user. See
    `friend_service.dart`.
  - `users/{uid}/blockedBy/{blockerId}`: { createdAt } (30 Sep 2026) — mirror
    written by the blocker so the blocked person's app hides them too; see
    `block_service.dart`.
- `posts/{id}`: { userId, userEmail, videoUrl (Bunny HLS playlist for new
  posts, Cloudinary mp4 for old ones — see §3), bunnyVideoId, videoReady,
  videoFailed (Sep 2026, see §3 "Video ready"), soundId ('' when the audio
  wasn't shared), soundTitle, soundOwnerName, hashtags, replyToPostId/
  replyToOwnerId/replyToOwnerName (video replies), caption,
  reactionCount (19 Nov 2026; WHO reacted = `posts/{id}/reactions/{uid}`
  {type, createdAt}, owner-only list - the old `reactions:{uid→type}` map
  is removed by /migrate-reactions), videoType('short'|'long'), createdAt, videoSpeed,
  filterType, blurBackground, textOverlays, effectsBaked (checked by
  `home_screen.dart`'s playback code, but no current upload path actually
  writes it true - effects are always applied live, never pre-baked; this
  flag looks like unused/future-proofing groundwork), plus repost fields
  (repostByName, repostByUserId, repostByPhoto, repostNote) when the item is
  a repost }
  - `posts/{id}/comments/{id}` (+ `.../replies/{id}`): { userId, displayName,
    photoUrl, text, reactions, createdAt, hidden?, hiddenAt? } — rules
    (`isPostOwner()`): author can delete; video owner can delete and may
    change only `hidden`/`hiddenAt`; the author can't touch those two.
  - `posts/{id}/views/{uid}`, `posts/{id}/saves/{uid}`, `posts/{id}/shares/{uid}`
    — one doc per user, used for counting.
- `stories/{id}`: { userId, userName, userPhoto, mediaUrl, mediaType('image'|
  'video'), createdAt, expiresAt, filterType, textOverlays; video only:
  videoSpeed, bunnyVideoId, videoReady, videoFailed; image only:
  imageAspectRatio; optional music: soundId, soundTitle, soundOwnerName,
  soundSourceUrl (absent = play the video's own audio), soundStartOffset }
  — filtered by `expiresAt > now` (14-hour lifetime); older stories may lack
  the Sep 2026 fields and still work.
  - `stories/{id}/reactions/{uid}`: { uid, type, userName, userPhoto, createdAt }
- `chats/{chatId}` (chatId = sorted `{uidA}_{uidB}`): { participants: [uidA,
  uidB], lastMessage, lastMessageAt, lastSenderId, lastCallAt, unread:
  {uid: count} (4 Oct 2026; rules: create = friends; update = friends,
  OR only resetting my own `unread.<me>` to 0) }, plus
  `messages`/`activity` subcollections. A message: { senderId, type
  (text/image/audio), text/imageUrl/audioUrl, seen, delivered (1 Oct
  2026), reactions: {uid: emoji} (optional), createdAt, storyId/storyThumb
  (story replies) }. Rules: the receiver may change only `seen`/`delivered`,
  or their own `reactions.<uid>` (`onlyMyReaction`, not when blocked).
- `calls/{chatId}`: { callerId, callerName, callerPhoto, calleeId, roomName,
  status ('ringing'/...), createdAt } — call signaling. See §3 for the two
  known bugs around this doc's lifecycle (decline-while-killed,
  cancel-while-ringing).
- `sounds/{id}` (id = source post or story id): { ownerId, ownerName, title,
  sourceUrl, sourcePostId | sourceStoryId, usageCount, createdAt, and since
  Sep 2026: status ('active'|'approved'|'removed'), rightsConfirmed,
  rightsConfirmedAt, reportedBy: [uid] }. Older sounds lack the moderation
  fields and stay visible.
- `reports/{id}`: { targetType ('post'|'comment'|'user'|'sound'), targetId,
  targetOwnerId, parentPostId?, reporterId, reason, status, createdAt } —
  write-only from the app; reviewed in the Console.
  Since 26 Oct 2026 the Worker writes them (`reports/{key}~{uid}`, +
  targetKey, targetPath, counted, source 'worker'); status pending ->
  rejected / accepted / dismissed by Ko's admin page (27 Oct).
- `reportTargets/{key}` (26-27 Oct 2026, Worker only, no rule): one per
  reported thing - counts per reason, priority, needsReview, hidden /
  limited, aiChecked / strictChecked_<reason>, appealed / appealMessage,
  reviewedOk, decision ('restored' | 'removed' | 'gone'), decidedAt.
- `moderationStrikes/{uid}` (27 / 30 Oct 2026, Worker writes, OWNER may
  read): { strikes (active at the last strike), postBanUntil,
  lastBanDays, lastReason, lastTargetPath, lastStrikeAt,
  needsAccountReview, userId, updatedAt }; `.../items/{reportKey}`: {
  kind, reason, targetPath, severe, createdAt, expiresAt (+90 days) } -
  one per Remove on /admin. See the 30-31 Oct note for the ladder.
- `reporterStanding/{uid}` (27 Oct 2026, Worker only, no rule): {
  rejected, accepted } - 3 rejected = that person's reports stop counting.
- `moderationActions/{id}` (Worker only, no rule): log of every automatic
  removal, report hide / limit, appeal and admin decision.
- `videoStatus/{bunnyVideoGuid}` (Sep 2026): { ready, failed, status,
  updatedAt } — written only by the Worker's Bunny webhook.
- `deletionRequests/{uuid}` (3 Oct 2026): { email (lower-cased),
  username, reason, status ('pending' → Ko sets 'done'), createdAt } —
  written only by the Worker's `/delete-request`; no rule exists, so apps
  can't read or write it. Ko handles each one by hand in the Console:
  find the email in Authentication, delete that account + its data
  within 30 days, then mark the request `done`. (A small admin tool could
  automate this later if requests grow.)
- Gifting/live: `users/{uid}` also holds `coins`, `lastLoginRewardDate`,
  and daily reward counters; `users/{uid}/followRewards/{targetId}`,
  `users/{uid}/supporters/{senderId}`; `liveStreams/{hostUid}` with
  `viewers`, `reactions`, `comments`, `gifts` subcollections.

**Firestore security rules:** source of truth is `firestore.rules` in the
repo root (§3); published by hand in the Firebase Console. If you add a
collection/field the client reads or writes, update that file and remind Ko
to paste + Publish it.

---

## 6. Current features (already built)

Auth + auto-login (with a mascot-guided login screen, recent-account
quick-switch, and Forgot Password) · Flyla mascot onboarding tour for
first-time users · full-screen video feed (short vs landscape, Smart-Fit
sizing) · media controls + scrub slider + mute · reactions / comments /
replies (instant send, delete own, video owner can hide/delete) · follow ·
view / like / comment / share / save counts · profile
stats + video viewer + delete own posts · camera/gallery profile photo ·
private Saved videos screen (Profile → bookmark icon) ·
Sky Note (24h cloud-bubble thought) · Fly Memories (on-this-day card) ·
13+ age gate at signup · back button returns to Home, double-back exits ·
video filters/speed/text-overlays/stickers chosen at upload time and
applied live at playback (never baked into the file) · sounds library ·
face-filter camera · hashtags · reposts with a personal note · share sheet
(WhatsApp/Messenger/Facebook/Telegram/X/SMS/Email/copy link/download) ·
search/discover · Shorts shelf in the Home feed · content/keyword
filtering · on-device caption translation (ML Kit; no Burmese support) ·
report a post or a user · two-way block (both people vanish for each
other everywhere; no messages or calls - also enforced in Firestore rules),
**Friends separate from Followers** (Facebook-style friend request phone
notifications with photo + Confirm/Delete; Add Friend / Requested / Respond /
Friends on the profile, request + accepted notifications, Friend Requests
screen with a badge on Messages, only friends can chat/call/reply to
stories; 4 Oct 2026),
unblock from Settings → Blocked accounts, the profile or the chat · chat (text/image/voice) + typing indicators + Sent/Delivered/Seen + message reactions; Messages
lists only my chats (Messenger style: preview + time, newest first) with
an "online now" strip of friends and "Suggested" friends · video/voice
calls (LiveKit, via a Cloudflare Worker token server) + CallKit-style
incoming-call UI/push + caller ring-back tone + working speaker toggle +
shared drawing + Picture-in-Picture · online-presence system (sparkle-star
badge, Firestore heartbeat, a foreground service so it survives the screen
locking) · live streaming (with host Reaction Pulse bar and end-of-live
Timeline Highlights) · cosmetic-only gifting (free coins, no cash-out) ·
in-app wallet · notifications ·
**Stories** (FB-style cards, 14h expiry, floating reactions, "who reacted"
list, a 15s trim cap + video speed/filter/text-overlay effects on story
videos, delete-own-story) · **network resilience** (status banner, adaptive
quality, load-error retry, upload retry, offline-persisted chat/feed,
disk-cached recently-watched Cloudinary videos) · video hosting on **Bunny
Stream** (migrated from Cloudinary; auto-transcoding/adaptive HLS/
thumbnails) with a real, physical, client-side **video trim** · profile
photos and story images on **Bunny Storage** · **(Sep 2026)** photo-story
effects (filter/text/stickers) · story music from the sounds library ·
sound copyright safeguards (rights checkbox, report, auto-hide at 5
reports, policy page) · full Firestore security rules · reliable Bunny
uploads (no more 0-byte videos) · instant playback of your own new video +
others only see it once encoded (Bunny webhook).

### Known, deliberately-not-yet-fixed gaps

- No true real-time "offline the instant they lose connection" presence
  (Fly has no Realtime Database) — presence is heartbeat + a 60s staleness
  window, which is accurate enough for the UI's purposes but not instant.
- Borrowed Sound doesn't work for new (Bunny-hosted) video posts — see §3;
  it's blocked at upload time with a message. (Trim, listed here in an
  earlier version of this file, now actually works - see §3.)
- **Security (Sep 2026; shared secret retired 7 Oct 2026):** the Worker
  verifies Firebase ID tokens, the app no longer contains
  `kAppSharedSecret`, and the `APP_SHARED_SECRET` Worker secret was
  deleted on 7 Oct 2026, so the old value in git history no longer works.
  Fixed 25 Oct 2026: `/token` only for a room the caller belongs in
  (identity = uid), and `/call-push` only between friends to the other
  person's own fcmToken (see the note at the top).
- **Coins are granted client-side** (`gifting.dart`); the rules only cap each
  write at +10. Fine while coins are free, but must move server-side
  (Worker) before coins are ever sold or cashed out.
- **Delete account (fixed Sep 2026):** it used to query posts by a
  non-existent `ownerId` field, leaving a deleted user's videos behind; it
  now uses `userId`, also marks their `sounds` as `removed`, unfollows
  everyone (deleting their entry in each followed user's `followers`) and
  deletes their `liveStreams` doc. The flow is deliberately hard to hit
  by accident: type DELETE to unlock the button (checked via a
  `ValueListenableBuilder` on the controller, letters only, autocorrect
  off — some keyboards never unlocked it with `onChanged`), then re-enter
  the password (eye icon to show/hide it); "Forgot password?" there emails
  a reset link to the account's own address (so only the email owner can
  finish; test accounts with made-up emails never receive it). **Since
  4 Oct 2026** `_deleteSocialData()` (top-level, end of
  profile_screen.dart) also clears, best-effort: `friends` (both sides),
  incoming `friendRequests`, `blocked` (+ the other person's `blockedBy`
  mirror), `saved`, `notifications`, `private/searchHistory`; then after
  deleting `users/{uid}` it calls the Worker's `/search-sync-me` so D1
  drops my name + posts. Still left behind (no server-side
  cleanup on the Spark plan): comments/reactions
  on other people's posts, other users' reposts of their videos, and other
  users' `following` entries pointing at them. (Bunny videos + Storage
  files are deleted since 3 Nov 2026 via the Worker's /delete-my-media.)
- `videoReady` filtering covers the Home feed and Stories bar only; profile
  grids, search and sound pages can still list a video that's still
  encoding. Phones on an **older app build** ignore `videoReady` entirely and
  show everything (force-update check exists since 2 Nov 2026: set
  MIN_APP_BUILD on the Worker to retire them).
  `LocalVideoCache` is memory-only (lost on app restart).
- Not built yet: sound strike system, song recognition (AudD), direct MP3
  upload, resumable (TUS) uploads.
- Offline replay of a previously-watched video only works for old
  Cloudinary posts, not new Bunny (HLS) ones — see §3.
- If the callee's app is **fully swiped away** and they tap Decline, the
  caller isn't told (plugin limitation) and waits for the 45s timer — see
  §3. (Caller hang-up now stops the callee's ringing in every state,
  fixed 27–28 Sep 2026.)
- Cloudinary account (cloud_name `dwx402gy4`) is currently **disabled**
  (usage-quota exceeded) — all old Cloudinary-hosted content (videos,
  profile photos, stories) is unplayable/unloadable until Ko either
  upgrades the plan or enough of the rolling 30-day usage window rolls off.
  Profile photos, stories and chat photos/voice notes no longer depend on
  it going forward (now on Bunny), but old Cloudinary-hosted ones are still
  affected.
- **Some networks can't reach Firestore at all (seen 1 Oct 2026).** On one
  test phone's mobile data / hotspot, every Firestore screen (Home,
  Profile, Chat) spun forever while online and showed cached data only when
  offline; the same phone on another Wi-Fi worked. Firestore uses a
  long-lived gRPC connection that some carriers/hotspots break (Auth and
  Bunny still work, so it looks like "only Fly is broken"). Not a code bug —
  check the network (other Wi-Fi, VPN, Private DNS off, Google Play
  services updated) before debugging code for "spinner only on one phone".

### To-do list (Ko's next steps, most urgent first — updated 21 Oct 2026)

**Order decided by Ko on 4 Nov 2026:** all code launch blockers are done
(Child Safety, force-update, delete-account Bunny files). NOW = fix and
polish the app the way Ko wants it (Ko sends the list: screenshot + where
+ what happens now + what he wants; one at a time). **Play Console comes
LAST** - when Ko says it's time, start by asking these 3 questions (still
unanswered):
  1. Does Ko already have a Google Play Developer account ($25)?
  2. If yes: Personal or Organization account, and when was it created?
     (A Personal account created after Nov 2023 must run a closed test
     with at least 12 testers for 14 days in a row before production.)
  3. Can Ko find 12 closed-testing testers (friends / family with a
     Gmail account)?

**Bug hunt 2 Dec 2026 (Ko: "find bugs only"; Play Console / Bunny card /
Workers Paid moved AFTER these).** **3 Dec 2026: everything except B9 is
fixed on DEV AND PROD (3 Dec 03:12 entry).** Found by reading the code (not yet
reproduced on a phone). Order agreed: 2 -> 1 -> 4+3 -> 5 -> 6.
  B1. **Emails readable by everyone (privacy, Play Data safety).**
      `main.dart` `_ensureUserDoc` + `profile_screen.dart` (~1435) write
      `email` on `users/{uid}`, and rules `users` = `allow read: if
      signedIn()` (includes LIST - one query = every email + fcmToken).
      Worse: `post_upload_manager.dart` writes `userEmail` on EVERY post
      and reposts copy it (`home_video_post.dart` ~1109), so anyone who
      can see a video can read its owner's email; several screens use it
      as a fallback name (`fallbackEmail`). Live / story / comment names
      fall back to the email's local part. Fix = app (stop writing,
      never show), a Worker migration that removes `email` / `userEmail`
      from old docs, then rules refuse them; maybe split users get/list.
      **ALL DONE on DEV and PROD 3 Dec 2026** (steps 1-2: the 2 Dec
      03:44 and 14:14 entries; PROD + step 3 rules: the 3 Dec 03:12
      entry).
  B2. ~~Post owner could set counts / userId / swap video~~ - **FIXED
      2 Dec 2026** (rules, both projects, see the 2 Dec 00:18 entry).
  B3. **FIXED on DEV 2 Dec 2026 (15:28 entry).** **Views lost if the
      app closes within 20 s** - `WatchedVideos.
      _pending` is memory only; the id is already in the saved watched
      list, so `mark()` never sends it again -> the view (S3) and the D1
      `seen` row are lost for good. Fix: keep `_pending` in
      SharedPreferences, push on app pause, resend at start.
  B4. **FIXED on DEV 2 Dec 2026 (15:28 entry).** **3-second rule
      bypass** - `_recordView()` writes `views/{me}` as
      soon as the video item is BUILT (even a 1 s swipe past); later the
      profile tile's `WatchedVideos.check()` finds that doc and calls
      `mark()` -> +1 view, passport stamp and hidden from For You for a
      video never really watched. Fix: write the views doc in the same
      place as `mark()` (after 3 s).
  B5. **FIXED on DEV 2 Dec 2026 (16:22 entry, daily cap 500).**
      **`/seen-add` takes any post id** - 100 ids per call, each new one
      = +1 view, also private posts the caller can't see; new accounts =
      unlimited fake views. Fix: per-uid daily cap in D1 and/or check the
      ids exist (and are 'everyone' or allowed) before counting.
  B6. **FIXED on DEV 2 Dec 2026 (16:47 entry, 30 uploads / 24 h).**
      **`/upload-video` has no limit** - any signed-in account can upload
      without end (Bunny encoding ~$0.05/min, balance small, no
      auto-recharge = all videos stop at $0); uploads never turned into a
      post have no owner record, so Delete account can't remove them.
      Fix: per-uid daily upload cap + record uid -> videoId in D1.
  B11. **Repost of a gone video** (Ko, 2 Dec 22:59) - a repost copies
      the video's url, so when the original is gone (owner deleted it,
      the owner's account was deleted or closed, or it was removed for
      the Guidelines) other people's reposts still show an empty video
      that can't play. Ko wants a clear message with the REASON each time.
      **FIXED on DEV 3 Dec 2026 (01:05 entry).** PROD: rules (postStatus)
      on aung-1756e + prod Worker + PROD APK.
**Live safety (Ko, 3 Dec 2026: no nudity / sexual content on Live -
BEFORE coins / gifts become money; Ko can't watch every live alone, so
AI first). Ko's answers: going live needs an "I am 18 or older"
confirmation; a live auto-stops after 3 different people report it.
Order: L5 -> L-AI -> L1 -> L2/L3/L4 -> (L6).**
  L5. **FIXED on DEV 4 Dec 2026 (00:05 entry).** Banned (postBanUntil /
      liveBanUntil) or closed accounts can't go live (Worker + rules).
  L-AI. **FIXED on DEV 4 Dec 2026 (17:40 entry).** The host's app sends one small camera frame every ~15 s to the
      Worker; the Worker checks it with OpenAI omni-moderation (already
      used for images / video frames, free); sexual / nudity -> end the
      live (LiveKit room + liveStreams doc), set liveBanUntil, show it on
      the admin page, appeal like videos. No frame for ~45 s -> end the
      live (a changed app can't just stop sending). Frames are not kept.
  L1. **FIXED on DEV 5 Dec 2026 (20:54 entry).** First time going live:
      Live Guidelines + "I am 18 or older" -> I agree. (The ban-before-
      camera and LIVE badge parts were done in the 4 Dec 00:58 entry.)
  L2. **FIXED on DEV 5 Dec 2026 (23:46 entry).** Viewer ⚑ Report on a
      live (Nudity / sexual, Minor in danger, Violence, Harassment, ...).
  L3. **FIXED on DEV 5 Dec 2026 (23:46 entry).** 3 different people
      report "Nudity / sexual" (or child safety) within ~5 min -> the
      Worker ends the live + liveBanUntil 24 h (L4: Ko can extend).
  L4. **FIXED on DEV + PROD 8 Dec 2026 (00:11 entry).** Admin page for live
      reports: End live / Live ban 1 d, 7 d, forever / Close account /
      Dismiss / Lift ban.
  L6. (maybe) Account at least 7 days old to go live.
**Future ideas (Ko, 4-5 Dec 2026 - talked about, NOT planned yet):**
  - **Fly Holo Call** (Ko's dream: the caller appears "in the room", made
    of their own colours / light). Honest limits told to Ko: a phone can't
    put light in the air - without extra hardware it's on the screen;
    real see-it-with-your-eyes needs a Pepper's-ghost plastic pyramid
    (Ko: no - users would have to buy / make one) or AR glasses (the
    future, 3-5 years). Phone-only ideas offered: (1) **Window Call** -
    front camera tracks my head, the caller moves in 3D like looking
    through a window (no glasses); (2) **Together Call** - both people's
    backgrounds removed, sitting together in one scene (tea shop,
    Shwedagon at night, beach), photo to share; (3) **Holo Mode** - the
    caller rebuilt from glowing light dots, forms on answer / breaks apart
    on hang-up. Suggested 1 + 3 = "Fly Holo Window". AR table plan (back
    camera, ARCore, tap the table, caller lands there; phone ~45 deg,
    40-60 cm): stage 1 call background blur / remove (ML Kit Selfie
    Segmentation), stage 2 ARCore demo on DEV, stage 3 Fly styling,
    later 3D avatar. Caveat: front + back camera at once only on some
    phones (else send voice + profile photo while in Holo). Ready for AR
    glasses later.
  - **Revenue ideas** (Ko: no money for a lawyer now; ads alone aren't
    enough): Fly Class (paid live lessons), passport stamps, Fly Local
    (local shops), direct ads sold to companies.
  - **Photo posts (Ko, 7 Dec 2026: not built yet, must not look like
    other apps).** Ideas offered: (1) **Postcard Flip** - tap the photo,
    it flips; the back has a handwritten-style note / 10 s voice / place
    stamp; (2) **Mood Glow** - the screen behind the photo glows in the
    photo's own colours; (3) **Voice Caption**; (4) **Photo Chain** - reply
    to a photo with a photo; (5) **Paper Plane** post animation; (6)
    **Time Capsule** (opens on a date, ties to Fly Memories). Basics: 1-10
    photos (swipe), Fly Lab filters / text / stickers, the existing image
    AI check + Who can watch, Bunny Storage. Suggested first version =
    basics + 1 + 2 + 3. Ko to pick; before or after the Play launch is
    Ko's call (~1-2 weeks of evenings).
  - **Launch estimate told to Ko (7 Dec 2026):** code left before Play =
    L4, old Cloudinary posts cleanup (unplayable), server AI re-check on
    `/upload-image`, Play prep (AAB, size, GPUPixel licence, Data safety)
    = ~2-3 weeks of evenings; closed test 12 testers x 14 days (can run
    in parallel); review 3-7 days -> ~5-7 weeks to public. Money: Play
    $25, Bunny top-ups, maybe Workers Paid $5/month. Ko to start finding
    the 12 testers now.
  B12. **FIXED on DEV 3 Dec 2026 (01:52 entry).** **Can't change who
      can see a video after posting** (Ko, 3 Dec 00:46) - the audience (Everyone / Friends / Only me) is only picked
      in `upload_screen.dart`; the video's ••• menu has only Delete. Add
      "Who can see this video" to the owner's ••• menu (reuse
      `post_audience.dart` picker; rules already let the owner change
      `audience`). Also small, same APK: map 429 `upload_limit` to a
      friendly line (see the 2 Dec 16:47 entry).
  B7. **FIXED on DEV 2 Dec 2026 (22:59 entry).** **Delete account
      half-done on a network drop** - Bunny files are
      deleted FIRST, then posts one by one; a failure in between leaves a
      live account with dead videos and a cleared watched list.
  B8. **FIXED on DEV 2 Dec 2026 (21:56 entry); on PROD 3 Dec (03:12).**
      **Notification spam** - `users/{uid}/notifications` create only
      checks `fromId == me`: anyone (even someone I blocked) can drop any
      text into my notifications.
  B10. **FIXED on DEV 2 Dec 2026 (20:58 entry).** **Push token stays
      on the old account after Sign out** - a phone
      that switches account keeps its `fcmToken` on the previous user's
      doc too, so that user's calls / chat pushes still ring this phone.
      Fix: delete my `fcmToken` before signOut (and the Worker could
      skip a token that another newer user doc also has).
  B9. (known) coins `+10` per write with no count limit = endless coins;
      `supporters` amounts written freely by the sender - To-do 1e.
  Small: `flushViewCounts` can count twice if Firestore wrote but the
  answer failed to parse (very rare); admin token in the URL of
  `/view-flush` / `/feed-rebuild` (stays in browser history).

**Scale plan 2 - millions of users (Ko asked 21 Nov 2026; nothing built
yet, one step at a time, DEV first):** rough cost per DAILY active user
per month after these fixes = ~$0.05-0.25, almost all of it video
bandwidth (Bunny CDN: Asia standard ~$0.03/GB, volume network ~$0.005/GB;
estimate ~7.5 GB per DAU per month = 20 min/day at 720p). Firestore,
Workers, D1, storage are small IF the reads are fixed. Steps:
  S1. **DONE on DEV 22 Nov 2026** (see the 22 Nov entry). Was: Home / For You / the
      full-screen feeds use `.snapshots()` on the newest 100 posts; every
      like / view / comment count change on ANY of those posts = 1 read on
      EVERY open phone (viewCount made this worse). Change the lists to a
      one-time `.get()` + paging (20 at a time, "load more" near the end,
      pull-to-refresh) and let only the VISIBLE post listen to its own doc
      for live numbers.
  S1b. **DONE on DEV 22 Nov 2026** (see the 22 Nov 01:45 entry). Was: each video on screen lists
      its WHOLE comments / shares / saves subcollections to count them
      (`_postSubStream` in home_video_post.dart) - a video with 10,000
      comments = 10,000 reads per view. Add commentCount / shareCount /
      saveCount on the post (rules step like viewCount + a one-time Worker
      migration), show the numbers, list comments only when the sheet opens.
  S2. **DONE on DEV 26 Nov 2026 and PROD 28 Nov 2026** (see the 26 Nov
      23:52 and 28 Nov 00:35 entries). Was: Server-made For You: a Worker builds the ranked candidate list
      (FeedMix-style score) every few minutes and caches it (KV / Cache
      API); the app pages through it -> Firestore reads ~0 for the feed,
      and new videos reach everyone, not only the newest 100.
  S3. **Views DONE on DEV + PROD 1 Dec 2026** (see the 1 Dec 23:28 entry;
      reactions = S3b, later if needed). Was: Hot counters: one Firestore doc takes ~1 write/s sustained; a viral
      post breaks that. Count views / likes in the Worker (D1 or Durable
      Object) and write the totals to the post every ~minute.
  S4. **App part DONE on DEV 23 Nov 2026** (data saver, see the 23 Nov
      21:38 entry); Bunny dashboard checked 24 Nov 2026 01:06 (prod already
      High Volume tier; card + limit only before the Play release). Was: Bunny volume network for the Stream pull zone,
      adaptive HLS (540p on mobile data), preload only the next 1-2 videos
      (first seconds), a Bunny monthly bandwidth limit as a safety cap
      (the Firebase budget alert is email only, it does NOT cap).
  S5. Search D1 -> Meilisearch / Typesense (already "Stage 2").
  S6. LiveKit live minutes + video moderation per upload: price them when
      live / uploads grow.
  Income needed before big scale (ads / creator gifts) - Ko decides.

**Fly Lab (repo `fly-lab`, see its LAB_NOTES.md):** since 16 Nov 2026 the
PHOTO / VIDEO EDITOR; live camera effects paused (R8 keep rules + CPU
delegate noted for any later merge). Editor: step 1 (engine) and step 3
(13 feeling templates + filters / adjust / length), step 4 (template
library, photo preview cards) and step 5 (42 templates + 12 stackable
effects, combine up to 3) WORK; cut-out templates dropped (17 Nov 2026).
Step 6 (33 effects) and the project editor E1-E4 WORK (19 Nov 2026).
Next: follow fly-lab `STUDIO_ROADMAP.md` (Phase 0 originality pass, then
transitions / video overlay / captions, Fly UX, Fly Social, merge). Every
editor task must follow the product direction there (own identity, no
copying of other editors). **Paused 19 Nov 2026** (Fly app first); P0.2
is on fly-lab branch `p0.2-river`, not merged.

**GPUPixel camera on prod (14 Nov 2026, code ready in both flavors):**
  a. ~~Open-source licences page~~ - DONE 15 Nov 2026 (Settings ->
     Open-source licenses, `open_source_licenses.dart`).
  b. ~~Prod APK~~ - DONE 15 Nov 2026 (`Fly-bn263190102.apk`, A and B).
  c. Before the Play Store release: re-check gpupixel issue #253
     (mars-face-kit licence) - if PixPark says the binary/models are NOT
     free for commercial use, swap the face detector (ML Kit face mesh).
Ready for that step: Child Safety Standards link
`https://livekit-token-worker.chakaboycom.workers.dev/child-safety`,
point of contact = Ko + chakaboycom@gmail.com, Privacy `/privacy`, Terms
`/terms`, account deletion page `/delete-account`; set prod
`MIN_APP_BUILD` / `LATEST_APP_BUILD` only after a Play release exists.
Release signing is ready (upload key, 6 Nov 2026) - upload an AAB
(`flutter build appbundle --release --flavor prod --build-number=$bn`)
with Play App Signing ON, then add Play's app-signing SHA-256 to
firebase_hosting assetlinks.json (redeploy) + Worker ANDROID_SHA256_EXTRA.

00. **After Premium + Early-Play (both libraries, done 16-17 Oct
    2026)** - still open: (1) done 21 Oct 2026: Bunny Billing checked - balance $9.30 (was
    $9.93 on 16 Oct; one $10 top-up on 3 Oct, no auto-recharge), October
    usage $0.70 = Stream add-ons (Premium Encoding) $0.58 + CDN $0.10 (18 GB,
    all Asia & Oceania) + Storage $0.02. Encoding is the cost that grows
    with uploads (~$0.05 per video minute): 100 new 30-second videos a
    day would be ~$2.5/day - re-check Billing monthly, and if it hurts,
    Premium Encoding can be turned off in the Stream library settings; (2) done 18 Oct
    (stories now play the original file and start instantly - idea if it
    is ever slow again: compress story uploads smaller, e.g. ~720p);
    (3)
    done 19 Oct 2026 (new posts are indexed in Search at once) and 20 Oct
    2026 (Zawgyi/Unicode + typo-tolerant Burmese search, Stage 1; later:
    Meilisearch/Typesense when Fly grows, see the 20 Oct note); (4) if the original is slow to start
    on weak phones, look at the moov atom / `faststart`. (Background
    posting with the "Posting... %" pill: done 18 Oct 2026.)

001. **"Who can watch" audiences (steps A, B1, B2, C done 24-25 Oct
    2026, see the notes at the top; live on dev AND prod since 25 Oct).**
    Next: **D**. (Done, kept for reference: **B** - Home feed / Shorts / full-screen queries stop downloading
    every post: For You = `where('audience', '==', 'everyone')` +
    `orderBy createdAt` + `limit` (paging), Following = per followed
    account (the backfill so a `==` query matches old posts is DONE,
    B1, 25 Oct); composite indexes
    (audience+createdAt, videoType+audience+createdAt, hashtags+audience
    +createdAt, soundId+audience, userId+audience) from the error links.)
    **C** - firestore.rules: posts `get`/`list` only if audience ==
    everyone, or owner, or (friends: users/{owner}/friends/{me} exists),
    or (followers: followers/{me} or friends/{me} exists); every query
    must then be provable (audience filter, or `userId ==` + audience
    `in` [...] chosen from my relationship); comments/views/saves
    subcollections of private posts too; publish to BOTH projects (dev
    first). Note: Bunny video URLs stay public if someone has the link -
    signed URLs later. **D** - change the audience after posting (owner
    long-press / ⋮ menu; also removes/re-adds the D1 search row; reposts
    of a post that became private should disappear).

01. **Content moderation (step 1 done 21 Oct 2026 - text word lists +
    OpenAI AI layer in the Worker, see the notes at the top).** Open bug:
    `ခွေးကောင်` without a space passes (see the 21 Oct note). (2)+(3) done
    22 Oct (pictures checked before upload, Render removed - see the note
    at the top; prod done 23 Oct). Also still to do: shut down the
    fly-moderation service in the Render dashboard (nothing calls it).
    Server-side video re-check: **done 25 Oct 2026** (dev + prod, see the
    note at the top). Re-check story/profile/chat images on the
    Worker's `/upload-image`: **done on DEV + PROD 8 Dec 2026 (00:29 entry)**. **Launch order agreed with Ko (25 Oct):**
    Store blockers first - (1) server-side video re-check DONE, (2) the
    two Worker security holes (`/token` any room, `/call-push` callerId)
    DONE 25 Oct, **(3) Report system DONE (steps 1 + 2 + 3 on dev 26-27 Oct, on prod
    28-29 Oct). Follow-ups: (a) clear report errors DONE on dev 29 Oct
    (prod APK not yet); my own video's ••• = "Under review - see
    why" + "Delete video" (never Report) DONE on dev 29-30 Oct (all tested);
    reported videos leave Home / Shorts - all of these DONE on dev AND
    prod (prod APK `Fly-bn10302018.apk`, 30 Oct);
    (b) what strikes do - DONE on dev AND prod 30 Oct - 1 Nov (steps A +
    B, prod APK `Fly-bn10312340.apk`); step C "Account status" screen DONE on dev AND prod 1 Nov (`Fly-bn11011809.apk`); (c) prod "AI: not checked yet" - DONE 1 Nov (one picture got no OpenAI answer that moment; modImageResult now retries once on 429 / 5xx / timeout, dev + prod Worker); (d) Under review chip - it never overlapped; chips removed, info moved into the ••• sheet (dev + prod 1 Nov)**, (4) Google Play Child Safety - DONE dev + prod 1-2 Nov [A page /child-safety; B child-safety removal = permanent ban (reason picker + minor tick, login disabled, videos hidden, account-closed screen); C Settings row; prod APK `Fly-bn11020115.apk`]
    Standards (CSAE page, in-app report, contact), (5) delete-account
    leftovers (Bunny files) - DONE dev + prod 3-4 Nov (`/delete-my-media`, Deleted account in chats, prod `Fly-bn263072347.apk`), (6) force-update check - DONE dev + prod 2 Nov (`/app-version`, app_update.dart, build numbers now yyDDDHHmm). "Who can watch" D
    and growth ideas come after launch. Then the Report system below. Older idea (3) images (profile photo, story image, chat photo) and
    story videos + story text. **Many languages (Ko's question, 21 Oct):**
    plan = layers - Worker word lists (Burmese + English now; more from
    LDNOOBW, CC BY 4.0, 27 languages, no Burmese - keep the attribution
    notice) + an AI model for every language (OpenAI omni-moderation:
    free, 40 languages tested, images for sexual/violence/self-harm) +
    Report with a review queue. AI part done 21 Oct (OpenAI). Terms +
    consent done 21 Oct. **Next (agreed 21 Oct, Facebook-style "report =
    signal, rules decide"):** Worker `POST /report` (verified reporter,
    one count per person) -> Worker re-checks the reported text with
    OpenAI: AI also flags it, or the reason is child safety / danger to
    life -> hide after 1 report; otherwise hide after 3 different
    people (anti-brigading); HIDE (`hiddenByReports`), never auto-delete;
    owner still sees it "Under review" + a notification with the reason
    + Appeal; never show who reported; user accounts are never auto-
    hidden; then an admin page (Worker + ADMIN token) for Ko to remove /
    restore. Video frames can't be AI-checked yet (only captions). Later:
    server-side enforcement (Worker re-checks
    after the write and deletes - a hacked app can skip the app-side
    check), strike/ban system, Report -> admin review page, "Are you
    sure?" nudge + creator comment filter, CSAM hash matching before
    Play Store. If Fly outgrows OpenAI's free limits, swap the provider
    inside the Worker only (app only knows /moderate-text). Also: grow
    `MOD_MY_BLOCK` / `MOD_MY_ALLOW` from real reports.

0. **Friends - leftovers** (all 4 steps done 4 Oct 2026: friend system,
   Friend Requests screen, chat/calls/story replies friends-only, new
   Messages list). Decisions Ko made: strict Facebook style - only friends
   can chat/call (no "message requests" folder for now); a request is one
   tap, no note; old chats with a non-friend stay readable with an "Add
   friend to keep chatting" banner. Friend request / accept phone
   notifications are done too (Worker `/friend-push`). (Done 25 Oct 2026: the
   Worker's `/call-push` - calls and chat pushes - now checks friendship.) (done 21 Oct 2026: `FriendService.start()` now also starts in
   `main_navigation_screen.dart` next to `BlockService.start()`.) (Unread-in-bold, the bottom-bar unread badge
   and delete-account cleanup of friends / requests / search history are
   done, 4 Oct 2026.) Still left behind on delete (needs a server, e.g.
   Cloud Functions now that we're on Blaze): Bunny files, comments /
   reactions on others' posts, others' reposts, others' `following` /
   `followers` / `blockedBy` entries, chat docs.
1. **Scale-proofing plan (agreed 3 Oct 2026, in this order):**
   (a, the Messages list, and b, search on Cloudflare D1, are done -
   4 Oct 2026, see §4 chat_screen.dart / search_service.dart.)
   Recent searches (TikTok/Facebook style) are done too (4 Oct 2026),
   and "Trending on Fly" from D1 (5 Oct 2026).
   c) separate Firebase projects for dev and prod - **done (5-7 Oct 2026)**: flavors + Firebase `fly-dev-58b29` + Worker `fly-dev-worker`
   - D1 `fly-search-dev` + Bunny library 771031 (see §3). New features
     should be tried in Fly Dev first. Composite indexes in fly-dev get
     created from the error links the first time a query needs one;
     d) split the huge files (home_screen.dart ~6,700 lines) into feature
     folders, a piece at a time - **step 1 done 9 Oct 2026**
     (`screens/home/home_fx_widgets.dart`, ~790 lines out), **step 2 done
     10 Oct 2026** (`screens/home/home_comments.dart`, ~1,110 lines out),
     **step 3 done 13 Oct 2026** (`screens/home/home_post_info.dart`,
     caption / hashtag screen / owner info, ~620 lines out), **step 4
     done 13 Oct 2026** (`screens/home/home_notification_post.dart`,
     ~345 lines out), **step 5 done 13 Oct 2026**
     (`screens/home/home_feeds.dart`, ~1,170 lines out; home_screen.dart
     ~3,150 lines), **step 6 done 15 Oct 2026**
     (`screens/home/home_video_post.dart`, `_VideoPostItem` ~2,640 lines;
     home_screen.dart is now ~510 lines). home_screen.dart split is
     DONE. Optional later: split `_VideoPostItemState` itself;
     e) move coins server-side (Worker) before coins are ever sold.
     Bunny was recharged 3 Oct 2026 (see §3) - keep an eye on the balance.
2. ~~Delete the `APP_SHARED_SECRET` Worker secret~~ - **done 7 Oct 2026**
   (prod Worker; fly-dev-worker never had it). Optional cleanup: remove
   the legacy `X-App-Secret` branch from `authenticateCaller()` in the
   Worker (deploy to BOTH Workers).
   **Bunny Storage password note (7 Oct 2026):** a Bunny Storage upload
   error `{"HttpCode":401,"Message":"Unauthorized"}` means the Worker's
   `BUNNY_STORAGE_PASSWORD` doesn't match Bunny's current password. Fix:
   Bunny -> Storage -> fly-images-aungdev756617 -> FTP & API Access ->
   Password **copy (📋) only - never 🔄 again** -> paste into BOTH
   Workers (✏️, Ctrl+A, Ctrl+V, Deploy). Happened once after the 6 Oct
   rotation; fixed the same night.
3. **Sound strike system** (repeat copyright offenders lose sound uploads).
4. **Delete old tiny videos** (uploaded before the orientation guard) and
   re-upload them.
5. Before publishing: put the `/delete-account` link in Play Console's
   Data safety form (done on the Worker side 3 Oct 2026). Privacy Policy
   (`/privacy`, 20 Oct) and Terms of Use + Community Guidelines (`/terms`,
   21 Oct, with in-app consent) exist now - add their links in Play
   Console, have a lawyer read both before Fly earns money, and plan CSAM
   reporting (law) before the store release.
6. Optional / later: AudD song recognition, direct MP3 upload, resumable
   (TUS) uploads. (Force-update check DONE 2 Nov 2026.)
   (The login-screen show/hide password icon listed here before is already
   built — removed 27 Sep 2026.)

When one of these is done, remove it from this list in the same commit.

---

## 7. How to help (workflow) — the exact loop Ko expects

This is how every task ran in the Sep–Oct 2026 sessions, and Ko asked
(2 Oct 2026) that new chats keep doing it the same way.

**0. Start of a session.** Ko says "အလုပ်စလိုက်ရအောင် ဆရာ" (let's start).
Pull/clone the repo (`git pull`) so you edit the real latest code, then
offer a short **numbered menu** of next tasks (from the To-do list in §6 /
what's left from last time) and let him pick by number. Remind him of any
time-critical item (e.g. a low Bunny balance) first.

**1. Understand before editing.** Read the real files (not this file's
summary). For bugs, ask for a screenshot or a short screen recording - Ko
sends them readily (videos: extract frames with ffmpeg and look). Ask
precise either/or questions ("app fully closed, or in the background?",
"new APK on BOTH phones?"). Don't guess-and-rebuild repeatedly: if a fix
didn't work, find the real cause first (e.g. 1 Oct 2026: a "chat spinner"
was actually one phone's network blocking Firestore - §6).

**2. Deployed-by-hand files.** Before editing `cloudflare/livekit_token_worker.js`
or `firestore.rules`, ask Ko whether he changed it in the dashboard since
the last commit. If he isn't sure: have him open Cloudflare → Edit code
(or Firebase → Rules), `Ctrl+A`/`Ctrl+C`, paste over the repo file in VS
Code, save, then `git diff --ignore-cr-at-eol --stat <file>` - no output
means identical. (He may also just paste the live code into chat.)

**3. Deliver code.** Full-file rewrites, sent as files (one file card per
changed file), English comments, Burmese reply. In the reply:

- what was wrong / what changed, in plain Burmese, with ✅/⚠️ markers;
- a small table **"file → where it goes"** (`fly\lib\`, `fly\lib\screens\`,
  `fly\cloudflare\`, `fly\android\`). Ko replaces files by dragging in
  File Explorer → Replace, or with `Copy-Item ... -Force`. Never Notepad
  for .dart/.gradle/.kts/.xml (BOM); VS Code paste is fine;
- Worker change → click-by-click Deploy steps (VS Code `Ctrl+A/C` → Cloudflare
  Edit code `Ctrl+A/V` → Deploy, don't touch Secrets); rules change →
  Firebase Console → Firestore Database → Rules → paste → Publish.

**4. Analyze first, one command at a time.** Give
`flutter analyze <only the changed files>` alone and ask for the output.
Ko asked "run both at once?" - the answer is no: analyze first, build only
after you've read it. When reading his output: say clearly "error မရှိပါဘူး ✅"
or point at the real error. Pre-existing, harmless noise to ignore:
`withOpacity` deprecations, `unnecessary_cast`, `use_build_context_synchronously`,
`_CommentBubbleIcon` unused, and the `test\widget_test.dart` "MyApp isn't a
class" error (old template test, doesn't affect the APK). Mention which
new infos came from your own code if any.

**5. Build + test checklist - THE APK RECIPE (Ko's rule, 29 Oct 2026:
"no more APK problems").** Every APK that goes to a phone follows these
steps, in this order, one block at a time, reading Ko's output in
between. Never shorten it, never skip the clean, never send only half
of the string check. Why: stale APKs cost whole evenings on 9, 10, 12,
18 and 29 Oct 2026, and a missing build number on 27-28 Oct.

  **5a. Clean first - ALWAYS** (not only "when something looks stale";
  on 29 Oct a normal 362 s build still shipped the OLD report text):
  `cd android; .\gradlew --stop; cd ..`
  `Get-Process java, javaw -ErrorAction SilentlyContinue | Stop-Process -Force`
  `Remove-Item build -Recurse -Force` → `Test-Path build` must be `False`
  (still `True`: `Start-Sleep -Seconds 5; Remove-Item build -Recurse -Force`)
  → `flutter clean` (no "Failed" line) → `flutter pub get`.

  **5b. Build + copy in ONE line** (so `$bn` can't be lost - in a new
  terminal `$bn` is empty and the copy became `FlyDev-bn-clean.apk` on
  29 Oct). The build number is mandatory: `pubspec.yaml` is `1.0.0+1`,
  and without `--build-number` Android refuses the update ("package
  appears to be invalid" / "There was a problem while parsing the
  package", 27-28 Oct). **Format since 2 Nov 2026: `yyDDDHHmm`** (2-digit
  year + day of the year 001-366 + hour + minute, e.g. 2 Nov 2026 22:13 =
  `263062213`). The old `MMddHHmm` (last one `11020115`) would have gone
  DOWN on 1 Jan (`0101....` < `1231....`) - Android refuses a lower
  build as an update, Play refuses a lower versionCode, and the
  force-update check (`/app-version`, screens/app_update.dart) compares
  these numbers. `yyDDDHHmm` only grows until 2099 and stays under Play's
  2,100,000,000 limit. Never go back to `MMddHHmm`. Since 6 Nov 2026
  release builds are signed with Fly's upload key (needs
  `android/key.properties` + `C:\Users\AUNG\fly-keys\fly-upload.jks`).
  Optional key check (NOT `keytool -printcert -jarfile` - it only reads
  old v1 signatures and prints nothing for Fly's v2/v3 APKs):
  `$as = Get-ChildItem "$env:LOCALAPPDATA\Android\Sdk\build-tools" -Recurse -Filter apksigner.bat | Select-Object -Last 1; & $as.FullName verify --print-certs <apk> | Select-String "SHA-256"`
  = `9c8a679b728bdefda2824f1a236f179dd9ac8ca12f61a579102de21692e5b7d9`. Dev:
  `$d = Get-Date; $bn = '{0:yy}{1:D3}{0:HHmm}' -f $d, $d.DayOfYear; flutter build apk --release --flavor dev --build-number=$bn; Copy-Item build\app\outputs\flutter-apk\app-dev-release.apk "FlyDev-bn$bn.apk" -Force; Write-Output "FlyDev-bn$bn.apk"`
  Prod: the same with `--flavor prod`, `app-prod-release.apk` and
  `"Fly-bn$bn.apk"`. The printed name must contain the number.

  **5c. String check = ALWAYS A PAIR, on the copied file** (one block,
  the assistant fills in both strings AND the real APK name from 5b's
  output - never send `<number>` for Ko to replace (2 Nov 2026 it was
  pasted as-is and failed) - ASCII only, a whole sentence):
  `Remove-Item $env:TEMP\flycheck -Recurse -Force -ErrorAction SilentlyContinue; Copy-Item FlyDev-bn<number>.apk $env:TEMP\flycheck.zip -Force; Expand-Archive $env:TEMP\flycheck.zip $env:TEMP\flycheck -Force`
  `Select-String -Path $env:TEMP\flycheck\lib\arm64-v8a\libapp.so -Pattern '<NEW string>' -SimpleMatch -CaseSensitive -Quiet` → must be `True`
  `Select-String -Path $env:TEMP\flycheck\lib\arm64-v8a\libapp.so -Pattern '<OLD string>' -SimpleMatch -CaseSensitive -Quiet` → must be `False`
  The OLD string is text the change removed or replaced (e.g. 29 Oct:
  NEW `Check your connection and try again`, OLD `Could not send the
  report. Please try again.`). NEW True + OLD True = stale build: go back
  to 5a. Don't send the APK until it is True / False. If a change only
  adds code and removes no text, pick an OLD string from the previous
  version of a changed file that is really gone. If the change adds and
  removes no text at all (e.g. only hides a button), use the pair from
  the last text change - it still proves the build isn't stale - and the
  phone test (5e) is the proof of the change itself.

  **5d. Send exactly that file.** Never send `app-dev-release.apk` /
  `app-prod-release.apk` / `app-debug.apk` (Drive and Downloads keep old
  copies with the same name - on 29 Oct the phone installed an old
  `app-dev-release.apk` from Drive). Drive: wait for "upload complete" on
  the PC; on the phone Drive → the file's ⋮ → **Download** (tapping the
  file only previews it) → wait for "Download complete" → Files →
  Downloads → tap it → **Update** → "App installed". Never uninstall the
  prod app (real data). Afterwards delete old APKs from Drive, so the
  next one can't be mixed up. (USB "File transfer" into the phone's
  Download folder also works.)

  **5e. Prove the phone runs it.** Close the app from Recents, reopen;
  Fly Dev shows the red DEV ribbon (prod doesn't). If the phone still
  shows OLD text, the phone did not get this APK or the APK is stale -
  re-check 5c and 5d before touching any code.

Then install on **both** test phones (A and B, vivo) and give a
numbered A/B test script with the exact expected result for each step
("B: close Fly from Recents → A sends → B gets 🔔 …, A shows ●✓
Delivered"). Mention vivo quirks (Settings → Battery → Fly → allow
background activity) when push or background work is involved.
String-check gotchas (11 Oct 2026): add **`-CaseSensitive`** (without it
a short word like `Creator` matches some library's "creator" and gives
a false `True`); a Dart string with any emoji / non-ASCII character is
stored as UTF-16, so search it with **`-Encoding Unicode`** or pick an
ASCII-only string; best is a pair - an OLD string must be `False` and a
NEW one `True`. Clear the old extract first
(`Remove-Item $env:TEMP\flydev -Recurse -Force`). If the APK still has
the old code even though the .dart file is new, run **`flutter clean`**
→ `flutter pub get` → build again (a stale build cache did exactly
this on 10 Oct 2026). A `flutter clean` line "Failed to remove build"
means a Java/Gradle process still holds files in `build` - and then the
APK CAN come out stale (12 Oct 2026: string check `False`, build only
69s). Fix BEFORE building (never after a good build - it deletes the
APK): `cd android; .\gradlew --stop; cd ..` →
`Get-Process java, javaw -ErrorAction SilentlyContinue | Stop-Process -Force`
→ `Remove-Item build -Recurse -Force` → `Test-Path build` must be
`False` → `flutter clean` (no "Failed") → pub get → build (a real
rebuild takes ~3-5 min). The string-check copy in
`$env:TEMP\flyprod.zip` is a usable APK backup. If `Test-Path build`
is still `True` right after killing Java, wait and retry:
`Start-Sleep -Seconds 5; Remove-Item build -Recurse -Force` (the killed
process needs a moment to let go of the files).
Gradle cache error (23 Oct 2026): a build log full of
`CorruptedCacheException ... file-access.bin` (journal-1) - the build
still works, the APK is fine. It came after force-killing Java. Fix:
`.\gradlew --stop`, kill java, then
`Remove-Item "$env:USERPROFILE\.gradle\caches\journal-1" -Recurse -Force`
(if "being used by another process": close VS Code / restart Windows and
run it before opening VS Code). Gradle rebuilds that folder by itself.
A notification that never shows: open Wallet → Push notifications →
Test notification / Refresh log first - it shows `shown:` or the exact
`SHOW FAILED:` error (12 Oct 2026 it was `invalid_icon`, see §4 Native
Android `keep.xml`).

**6. Ko confirms ("ဟုတ် အဆင်ပြေတယ် ဆရာ 🥰").** In that SAME reply, send the
updated **AI_CONTEXT.md as a full file** (his standing rule) plus commit
steps:

- First verify the files really landed in the project - Ko's browser
  sometimes saves straight into the project folder and sometimes not into
  Downloads at all. Use a unique-line check, e.g.
  `Select-String -Path AI_CONTEXT.md -Pattern "<a phrase only the new version has>"`
  (and the same for the Worker/rules). If missing, find it with
  `Get-ChildItem $env:USERPROFILE -Recurse -Filter "<name>*" | ...` and check
  name (`(1)`), size and LastWriteTime before copying. In Sep 2026 wrong
  files were committed twice by skipping this.
- Then `git add <each file by name>` → `git status` (tell him how many files
  must be listed, e.g. "file ၉ ခု") → `git commit -m "<English summary>"` →
  `git push`. "LF will be replaced by CRLF" warnings are harmless.
- Read his pasted output: if a file is missing from `git status` (most
  often `firestore.rules` or the Worker), stop and fix it with a follow-up
  sync commit before moving on.
- After his push, pull your own clone so you stay in sync.

**7. Close the loop.** One or two lines on what's done, then the numbered
menu of what's next. If it's very late (he often works past midnight),
it's fine to suggest resting.

Other standing points:

- Never ask Ko to paste secrets/tokens. Before any Delete button, tell him
  to read the dialog title first.
- Prefer reusing what exists (e.g. chat push reused the call push route;
  notification → video reused `_VideoPostItem`) and keep diffs small and
  isolated; Fly stream rule: build Firestore streams once (initState), never
  inside `build()`.
- Keep this file current: update the relevant §3/§4/§5/§6 entries and the
  "Latest small update" line at the top with every confirmed task, and
  remove finished items from the To-do list.