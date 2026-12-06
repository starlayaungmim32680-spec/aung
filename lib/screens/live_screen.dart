import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:collection/collection.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'video_call_screen.dart' show kTokenServerUrl;
import 'worker_auth.dart';
import 'moderation_service.dart';
import 'gifting.dart';

// Shared helper: gets a LiveKit access token + server url from our own
// token-minting server (see livekit_token_worker.js) - the same one the
// 1-on-1 calls use.
Future<Map<String, String>?> _fetchLiveKitConnectionDetails({
  required String roomName,
  required String participantName,
}) async {
  try {
    final uri = Uri.parse(kTokenServerUrl);
    final response = await http.post(
      uri,
      headers: {
        ...await workerAuthHeaders(),
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'room_name': roomName,
        'participant_name': participantName,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final String? token = data['participantToken'] as String?;
      final String? url = data['serverUrl'] as String?;
      if (token != null && url != null) {
        return {'token': token, 'url': url};
      }
    }
    // 3 Dec 2026 (Live safety L5): the Worker refused the HOST (strikes,
    // Live turned off, closed account) - {'refused': one sentence to show}.
    if (response.statusCode == 403 || response.statusCode == 503) {
      try {
        final Object? data = jsonDecode(response.body);
        if (data is Map && data['message'] is String) {
          return {'refused': data['message'] as String};
        }
      } catch (_) {}
    }
    return null;
  } catch (_) {
    return null;
  }
}

// ---------------------------------------------------------------------
// Broadcaster
// ---------------------------------------------------------------------

// Screen the host uses to start and run their own live stream. Publishes
// camera + mic to a LiveKit room named "live_{uid}" and keeps a
// liveStreams/{uid} Firestore doc up to date so viewers can find it.
class GoLiveScreen extends StatefulWidget {
  final String title;

  const GoLiveScreen({super.key, this.title = ''});

  @override
  State<GoLiveScreen> createState() => _GoLiveScreenState();
}

class _GoLiveScreenState extends State<GoLiveScreen> {
  Room? _room;
  EventsListener<RoomEvent>? _listener;
  LocalVideoTrack? _localVideoTrack;

  bool _connecting = true;
  bool _isFrontCamera = true;
  String? _error;
  bool _ending = false;

  // 4 Dec 2026 (Live safety L-AI): one small camera frame every 15 s goes
  // to the Worker's AI check (POST /live-frame). The Worker answers ok /
  // warning (fix it now) / ended (2nd nudity frame within 60 s - the live
  // is over and going live is off for 24 h). Frames are not stored.
  // 6 Dec 2026 (Ko: catch more): 15 s -> 5 s between AI checks, and the
  // first check 1 s after going live (was 3 s).
  static const Duration _frameEvery = Duration(seconds: 5);

  // 5 Dec 2026 (Live safety L1): raise this when the Live Guidelines change
  // so every host agrees to the new ones once.
  static const int _liveRulesVersion = 1;

  // 4 Dec 2026 (Ko): beauty is simply ON when the live starts - smooth,
  // fair skin, no options. Native GPUPixel frame processor on the camera
  // track (android LiveBeauty.kt, channel fly/live_beauty).
  static const MethodChannel _beautyChannel = MethodChannel('fly/live_beauty');
  // 4 Dec 2026 (Ko): fairer + brighter; LiveBeauty.kt also lifts the light
  // in a dark room.
  // 0.6 (was 0.7): a bit less smoothing keeps eyes / hair sharp for viewers.
  static const double _beautySmooth = 0.6;
  static const double _beautyWhite = 0.28;
  Timer? _frameTimer;
  bool _frameBusy = false;
  String? _safetyWarning;
  Timer? _warningTimer;
  // 5 Dec 2026 (Ko: viewers' picture blurry / blocky / choppy on 4G):
  // LiveKit tells us when MY upload is weak - show it so the host knows
  // it's the network (move closer to WiFi) and not the app.
  bool _weakNet = false;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';
  String get _roomName => 'live_$_uid';

  @override
  void initState() {
    super.initState();
    // Don't let the phone dim/lock while broadcasting.
    WakelockPlus.enable();
    _goLive();
  }

  Future<void> _goLive() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _connecting = false;
        _error = 'You need to be signed in to go live.';
      });
      return;
    }

    // Look up my own display name/photo for the live card viewers will see
    // 2 Dec 2026 (B1): never a name made from my email.
    String hostName = 'Fly user';
    String hostPhoto = '';
    bool agreedToLiveRules = false;
    try {
      final myProfile =
          await FirebaseFirestore.instance.collection('users').doc(_uid).get();
      final data = myProfile.data();
      hostName = (data?['displayName'] as String?)?.trim().isNotEmpty == true
          ? data!['displayName']
          : hostName;
      hostPhoto = (data?['photoUrl'] as String?) ?? '';
      final Object? v = data?['liveAgreeVersion'];
      agreedToLiveRules = v is num && v >= _liveRulesVersion;
    } catch (_) {
      // Keep fallback name
    }

    // 5 Dec 2026 (Live safety L1): the first time I go live, the Live
    // Guidelines + "I am 18 or older". Saved on my users doc
    // (liveAgreedAt / liveAgreeVersion) so it's asked only once - a new
    // _liveRulesVersion asks everyone again. "Not now" = back, no live.
    if (!agreedToLiveRules) {
      if (!mounted) return;
      final bool agreed = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            isDismissible: false,
            enableDrag: false,
            backgroundColor: Colors.transparent,
            builder: (_) => const _LiveGuidelinesSheet(),
          ) ??
          false;
      if (!agreed) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      try {
        await FirebaseFirestore.instance.collection('users').doc(_uid).set({
          'liveAgreedAt': FieldValue.serverTimestamp(),
          'liveAgreeVersion': _liveRulesVersion,
        }, SetOptions(merge: true)).timeout(const Duration(seconds: 15));
      } catch (_) {
        // Agreed on this phone just now - go on; asked again next time.
      }
      if (!mounted) return;
    }

    final details = await _fetchLiveKitConnectionDetails(
      roomName: _roomName,
      participantName: hostName,
    );

    if (details == null) {
      setState(() {
        _connecting = false;
        _error = 'Could not reach the live server to get an access token.\n'
            'Check your internet connection and try again.';
      });
      return;
    }
    // 3 Dec 2026 (Live safety L5): not allowed to go live right now.
    if (details['refused'] != null) {
      setState(() {
        _connecting = false;
        _error = details['refused'];
      });
      return;
    }

    // Ask for camera + mic. Without these granted, publishing the local
    // tracks below throws and the stream can't start. 4 Dec 2026: asked
    // AFTER the Worker said I may go live (L5) - a banned account isn't
    // asked for the camera for nothing.
    try {
      final statuses = await [
        Permission.camera,
        Permission.microphone,
      ].request();

      final bool cameraOk = statuses[Permission.camera]?.isGranted ?? false;
      final bool micOk = statuses[Permission.microphone]?.isGranted ?? false;

      if (!cameraOk || !micOk) {
        setState(() {
          _connecting = false;
          _error = 'Camera and microphone permission are required to go '
              'live.\nPlease enable them in Settings > Apps > fly > '
              'Permissions.';
        });
        return;
      }
    } catch (e) {
      setState(() {
        _connecting = false;
        _error = 'Could not request camera/microphone permission:\n$e';
      });
      return;
    }

    try {
      // 4 Dec 2026 (Ko: viewers' picture wasn't clear): 720p camera, 30 fps,
      // up to 2.5 Mbps. 2nd try (Ko's screenshots: the host's own preview
      // sharp, the viewer's picture soft = the SENT video was made smaller):
      // simulcast OFF (one 720p stream - less work for the phone, which is
      // also running the beauty, and no small layer for the server to pick).
      // 3rd try (Ko: still soft + choppy when the host moves): H.264 instead
      // of LiveKit's default VP8 - Android phones encode H.264 in HARDWARE
      // (VP8 is mostly done by the CPU, which the beauty also needs), and it
      // looks sharper at the same bitrate. `balanced` (not
      // maintainResolution): when the network / phone is busy WebRTC trades
      // a little of both instead of dropping the frame rate (= choppy).
      final room = Room(
        roomOptions: RoomOptions(
          defaultCameraCaptureOptions: const CameraCaptureOptions(
            params: VideoParametersPresets.h720_169,
          ),
          defaultVideoPublishOptions: const VideoPublishOptions(
            // 5 Dec 2026 (4th try, Ko: host on 4G, viewer on a hotspot ->
            // blurry + blocky + choppy): 2.5 Mbps was more than a 4G
            // upload keeps up with, so packets were lost (blocks) and
            // frames dropped (choppy). 1.6 Mbps at 24 fps is still sharp
            // for 720p H.264 and fits a normal 4G upload.
            videoEncoding: VideoEncoding(
              maxBitrate: 1600 * 1000,
              maxFramerate: 24,
            ),
            videoCodec: 'h264',
            backupVideoCodec: BackupVideoCodec(enabled: false),
            simulcast: false,
            degradationPreference: DegradationPreference.balanced,
          ),
        ),
      );
      final listener = room.createListener();
      listener.on<ParticipantConnectedEvent>((event) => setState(() {}));
      listener.on<ParticipantDisconnectedEvent>((event) => setState(() {}));
      listener.on<ParticipantConnectionQualityUpdatedEvent>((event) {
        if (event.participant is! LocalParticipant || !mounted) return;
        final bool weak = event.connectionQuality == ConnectionQuality.poor ||
            event.connectionQuality == ConnectionQuality.lost;
        if (weak != _weakNet) setState(() => _weakNet = weak);
      });
      // 4 Dec 2026 (L-AI): the Worker can close the room (AI check, or no
      // frames for 3 min). If I didn't end it myself, say so.
      listener.on<RoomDisconnectedEvent>((event) {
        if (_ending || !mounted) return;
        _stopFrameChecks();
        _disableBeauty();
        setState(() {
          _error ??= 'Your live has ended.';
          _room = null;
          _localVideoTrack = null;
        });
        unawaited(_explainEnd());
      });

      await room.connect(details['url']!, details['token']!);
      await room.localParticipant?.setCameraEnabled(true);
      await room.localParticipant?.setMicrophoneEnabled(true);

      final localPub = room.localParticipant?.videoTrackPublications
          .where((p) => p.track != null)
          .firstOrNull;

      // Mark this stream as live so it shows up for viewers
      await FirebaseFirestore.instance.collection('liveStreams').doc(_uid).set({
        'hostId': _uid,
        'hostName': hostName,
        'hostPhoto': hostPhoto,
        'roomName': _roomName,
        'title': widget.title,
        'status': 'live',
        'startedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() {
        _room = room;
        _listener = listener;
        _localVideoTrack = localPub?.track as LocalVideoTrack?;
        _connecting = false;
      });
      _startFrameChecks();
      unawaited(_enableBeauty());
    } catch (e) {
      // Show the real error - a generic message hides whether this was a
      // permission problem, a Firestore rules problem, or a LiveKit one.
      setState(() {
        _connecting = false;
        _error = 'Could not start the live stream:\n$e';
      });
    }
  }

  Future<void> _enableBeauty() async {
    final String? id = _localVideoTrack?.mediaStreamTrack.id;
    if (id == null) return;
    try {
      await _beautyChannel.invokeMethod('enable', {
        'trackId': id,
        'smooth': _beautySmooth,
        'white': _beautyWhite,
      });
    } catch (_) {
      // No beauty is fine - the live goes on with the plain camera.
    }
  }

  void _disableBeauty() {
    _beautyChannel.invokeMethod('disable').catchError((_) => null);
  }

  void _startFrameChecks() {
    _frameTimer?.cancel();
    // First check right after going live, then every 5 s.
    Timer(const Duration(seconds: 1), _checkFrame);
    _frameTimer = Timer.periodic(_frameEvery, (_) => _checkFrame());
  }

  void _stopFrameChecks() {
    _frameTimer?.cancel();
    _frameTimer = null;
  }

  Future<void> _checkFrame() async {
    final LocalVideoTrack? track = _localVideoTrack;
    if (_frameBusy || _ending || _room == null || track == null || !mounted) {
      return;
    }
    _frameBusy = true;
    try {
      // Grab the current camera picture and shrink it (~288 px wide PNG,
      // ~100 KB) - enough for the AI, light on mobile data.
      final raw = await track.mediaStreamTrack.captureFrame();
      final ui.Codec codec = await ui.instantiateImageCodec(
        raw.asUint8List(),
        targetWidth: 288,
      );
      final ui.FrameInfo frame = await codec.getNextFrame();
      final ByteData? png =
          await frame.image.toByteData(format: ui.ImageByteFormat.png);
      frame.image.dispose();
      codec.dispose();
      if (png == null) return;

      final http.Response res = await http
          .post(
            Uri.parse('$kTokenServerUrl/live-frame'),
            headers: {
              ...await workerAuthHeaders(),
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'image': base64Encode(png.buffer.asUint8List())}),
          )
          .timeout(const Duration(seconds: 25));
      if (!mounted || res.statusCode != 200) return;
      final Object? data = jsonDecode(res.body);
      if (data is! Map) return;
      final String message = (data['message'] as String?) ?? '';
      if (data['ended'] == true) {
        await _endedBySafety(message);
      } else if (data['warning'] == true) {
        _showSafetyWarning(message);
      }
    } catch (_) {
      // One missed frame is fine - the next one comes in 5 s.
    } finally {
      _frameBusy = false;
    }
  }

  void _showSafetyWarning(String message) {
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    _warningTimer?.cancel();
    setState(() => _safetyWarning = message);
    _warningTimer = Timer(const Duration(seconds: 12), () {
      if (mounted) setState(() => _safetyWarning = null);
    });
  }

  // The Worker already ended the live (doc + room) - just show why.
  Future<void> _endedBySafety(String message) async {
    _stopFrameChecks();
    _disableBeauty();
    _warningTimer?.cancel();
    _ending = true;
    try {
      await _room?.disconnect();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _safetyWarning = null;
      _room = null;
      _localVideoTrack = null;
      _error = message.isNotEmpty
          ? message
          : 'Your live was ended because it broke the Live Guidelines.';
    });
  }

  // 5 Dec 2026 (Live safety L3): the room closed and I didn't end it -
  // if viewers' reports ended it, say so (the Worker wrote endedBy).
  Future<void> _explainEnd() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('liveStreams')
          .doc(_uid)
          .get()
          .timeout(const Duration(seconds: 10));
      if (!mounted || doc.data()?['endedBy'] != 'reports') return;
      HapticFeedback.heavyImpact();
      setState(() => _error = _reportedEndMessage);
    } catch (_) {
      // Keep "Your live has ended."
    }
  }

  static const String _reportedEndMessage =
      'Your live was ended because several viewers reported it for breaking '
      'the Live Guidelines (nudity, sexual content or child safety). You can '
      'go live again in 24 hours.';

  Future<void> _flipCamera() async {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    final pub = lp.videoTrackPublications.firstOrNull;
    final track = pub?.track;
    if (track is LocalVideoTrack) {
      await track.setCameraPosition(
        _isFrontCamera ? CameraPosition.back : CameraPosition.front,
      );
      setState(() => _isFrontCamera = !_isFrontCamera);
      // The flip makes a new camera track - put the beauty on it again.
      unawaited(_enableBeauty());
    }
  }

  Future<void> _endLive() async {
    if (_ending) return;
    _stopFrameChecks();
    _disableBeauty();
    setState(() => _ending = true);

    // "Timeline Highlights": before marking the stream ended, scan its
    // whole reaction history for the 30-second window with the most
    // reactions, so the host gets a quick "this was your biggest moment"
    // recap instead of having to guess from memory.
    Map<String, dynamic>? highlight;
    try {
      final liveDoc = await FirebaseFirestore.instance
          .collection('liveStreams')
          .doc(_uid)
          .get();
      final Timestamp? startedTs = liveDoc.data()?['startedAt'] as Timestamp?;
      final reactionsSnap = await FirebaseFirestore.instance
          .collection('liveStreams')
          .doc(_uid)
          .collection('reactions')
          .orderBy('createdAt')
          .get();

      if (startedTs != null && reactionsSnap.docs.isNotEmpty) {
        final DateTime started = startedTs.toDate();
        const int windowSeconds = 30;
        final Map<int, int> windowCounts = {};
        for (final doc in reactionsSnap.docs) {
          final Timestamp? ts = doc.data()['createdAt'] as Timestamp?;
          if (ts == null) continue;
          final int secondsIn = ts.toDate().difference(started).inSeconds;
          final int windowIndex = secondsIn ~/ windowSeconds;
          windowCounts[windowIndex] = (windowCounts[windowIndex] ?? 0) + 1;
        }
        final MapEntry<int, int> peak =
            windowCounts.entries.reduce((a, b) => b.value > a.value ? b : a);
        highlight = {
          'highlightAtSeconds': peak.key * windowSeconds,
          'highlightReactionCount': peak.value,
          'totalReactions': reactionsSnap.docs.length,
        };
      }
    } catch (_) {
      // Highlight computation is a bonus, never block ending the stream.
    }

    try {
      // Keep the doc (marked "ended") instead of deleting it, so the live
      // still shows up - as a recap with its comment thread - afterward.
      await FirebaseFirestore.instance.collection('liveStreams').doc(_uid).set(
        {
          'status': 'ended',
          'endedAt': FieldValue.serverTimestamp(),
          if (highlight != null) ...highlight,
        },
        SetOptions(merge: true),
      );
    } catch (_) {}
    await _room?.disconnect();
    if (!mounted) return;
    if (highlight != null) {
      await _showHighlightRecap(highlight);
    }
    if (mounted) Navigator.pop(context);
  }

  // Small recap shown right after ending, summarizing the stream's peak
  // engagement moment - not tied to video playback (Fly doesn't record
  // live streams), just a quick "here's how it went" for the host.
  Future<void> _showHighlightRecap(Map<String, dynamic> highlight) async {
    final int seconds = highlight['highlightAtSeconds'] as int;
    final int minutesIn = seconds ~/ 60;
    final int secondsIn = seconds % 60;
    final String timeLabel =
        minutesIn > 0 ? '$minutesIn min ${secondsIn}s in' : '${secondsIn}s in';
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('🔥 Timeline Highlight',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Your biggest moment was $timeLabel, with '
          '${highlight['highlightReactionCount']} reactions in 30 seconds.\n\n'
          'Total reactions this stream: ${highlight['totalReactions']}.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Nice!', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmEnd() async {
    // 4 Dec 2026: nothing live any more (refused / failed / ended by the
    // safety check) - just leave, no "End live stream?" question.
    if (_room == null || _error != null) {
      if (_ending) {
        if (mounted) Navigator.pop(context);
      } else {
        await _endLive();
      }
      return false;
    }
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('End live stream?',
            style: TextStyle(color: Colors.white)),
        content: const Text('Your viewers will be disconnected.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('End', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _endLive();
    }
    return false; // We handle popping ourselves in _endLive
  }

  @override
  void dispose() {
    _stopFrameChecks();
    _disableBeauty();
    _warningTimer?.cancel();
    WakelockPlus.disable();
    _listener?.dispose();
    _room?.disconnect();
    // Best-effort cleanup if the screen is dismissed some other way -
    // still mark it ended rather than deleting, same as _endLive above.
    if (_uid.isNotEmpty) {
      FirebaseFirestore.instance.collection('liveStreams').doc(_uid).set(
        {
          'status': 'ended',
          'endedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      ).catchError((_) => null);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _confirmEnd,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (_connecting)
              const Center(
                child: CircularProgressIndicator(color: Colors.redAccent),
              )
            else if (_error != null)
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: SelectableText(_error!,
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center),
                ),
              )
            else if (_localVideoTrack != null)
              VideoTrackRenderer(_localVideoTrack!)
            else
              const Center(
                child: Text('Starting camera...',
                    style: TextStyle(color: Colors.white54)),
              ),
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 4 Dec 2026: no LIVE badge while connecting or when
                    // going live was refused / failed.
                    if (!_connecting && _error == null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    if (!_connecting && _error == null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('liveStreams')
                              .doc(_uid)
                              .collection('viewers')
                              .snapshots(),
                          builder: (context, snap) {
                            final int count = snap.data?.docs.length ?? 0;
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.remove_red_eye,
                                    color: Colors.white, size: 14),
                                const SizedBox(width: 4),
                                Text('$count',
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 13)),
                              ],
                            );
                          },
                        ),
                      ),
                    if (!_connecting && _error == null && _weakNet) ...[
                      const SizedBox(width: 8),
                      const _WeakNetChip(label: 'Weak connection'),
                    ],
                    const Spacer(),
                    if (!_connecting && _error == null) ...[
                      GestureDetector(
                        onTap: _flipCamera,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.cameraswitch,
                              color: Colors.white, size: 20),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    GestureDetector(
                      onTap: _confirmEnd,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_connecting && _error == null)
              Positioned(
                // 4 Dec 2026: below the top bar AND the coin badge (which
                // moved down so it no longer covers the X button).
                top: MediaQuery.of(context).padding.top + 104,
                left: 12,
                right: 12,
                child: _ReactionPulseBar(hostId: _uid),
              ),
            // 4 Dec 2026 (L-AI): "fix it now" warning from the AI check.
            if (_safetyWarning != null && _error == null)
              Positioned(
                top: MediaQuery.of(context).padding.top + 160,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F).withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.white, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _safetyWarning!,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1.3,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (!_connecting && _error == null)
              LiveInteractionLayer(hostId: _uid),
          ],
        ),
      ),
    );
  }
}

// "Reaction Pulse" - a small live-updating bar chart showing how heavily
// viewers are reacting (❤️😂😮👏🔥all counted together) over the last
// ~40 seconds, host-only, so the streamer can see which moments are
// landing without reading through the comment/reaction stream itself.
// 5 Dec 2026 (Live safety L1): shown the first time someone goes live.
// "I agree" stays off until "I am 18 or older" is ticked. Returns true when
// they agree, false for "Not now".
class _LiveGuidelinesSheet extends StatefulWidget {
  const _LiveGuidelinesSheet();

  @override
  State<_LiveGuidelinesSheet> createState() => _LiveGuidelinesSheetState();
}

class _LiveGuidelinesSheetState extends State<_LiveGuidelinesSheet> {
  bool _is18 = false;

  static const List<(IconData, String, String)> _rules = [
    (
      Icons.no_adult_content,
      'No nudity or sexual content',
      'Fly\'s AI checks your camera during the live. If it finds nudity or '
          'sexual content, your live ends and going live is paused for 24 hours.',
    ),
    (
      Icons.block,
      'No violence, hate or bullying',
      'No hurting, threatening or making fun of anyone, and no dangerous acts.',
    ),
    (
      Icons.child_care,
      'Keep children safe',
      'Never show a child in a sexual or unsafe way.',
    ),
    (
      Icons.lock_outline,
      'Respect privacy',
      'Don\'t show other people\'s private information without their OK.',
    ),
    (
      Icons.flag_outlined,
      'Viewers can report your live',
      'Breaking these rules can end your live and turn off Live for your account.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final double bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF16161C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sensors,
                    color: Colors.redAccent, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Before you go live',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Fly Live Guidelines',
                      style: TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final r in _rules)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(r.$1, color: Colors.white70, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.$2,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  r.$3,
                                  style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Material(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _is18 = !_is18),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    Checkbox(
                      value: _is18,
                      onChanged: (v) => setState(() => _is18 = v ?? false),
                      activeColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.white54, width: 1.5),
                    ),
                    const Expanded(
                      child: Text(
                        'I am 18 or older',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _is18 ? () => Navigator.of(context).pop(true) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.white12,
                disabledForegroundColor: Colors.white38,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                'I agree - go live',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Not now',
              style: TextStyle(color: Colors.white60, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

// 5 Dec 2026: small orange "weak connection" pill (host + viewer).
class _WeakNetChip extends StatelessWidget {
  final String label;

  const _WeakNetChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.signal_cellular_alt_1_bar,
              color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// 5 Dec 2026 (Live safety L2): the viewer's "Report this live" reasons.
// Keys = the Worker's REPORT_REASONS. Returns the picked key (null = closed).
class _LiveReportSheet extends StatelessWidget {
  const _LiveReportSheet();

  static const List<(String, IconData, String)> _reasons = [
    ('sexual', Icons.no_adult_content, 'Nudity or sexual content'),
    ('child_safety', Icons.child_care, 'A child may be in danger'),
    ('violence', Icons.dangerous_outlined, 'Violence or dangerous acts'),
    ('hate', Icons.block, 'Hate or bullying'),
    ('self_harm', Icons.healing_outlined, 'Self-harm or suicide'),
    ('spam', Icons.report_gmailerrorred_outlined, 'Spam or scam'),
    ('other', Icons.more_horiz, 'Something else'),
  ];

  @override
  Widget build(BuildContext context) {
    final double bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF16161C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(8, 12, 8, 8 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'Report this live',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              "Why are you reporting it? The host won't know it was you.",
              style: TextStyle(color: Colors.white60, fontSize: 13),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final r in _reasons)
                    ListTile(
                      leading: Icon(r.$2,
                          color: r.$1 == 'sexual' || r.$1 == 'child_safety'
                              ? Colors.redAccent
                              : Colors.white70),
                      title: Text(
                        r.$3,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 15),
                      ),
                      trailing: const Icon(Icons.chevron_right,
                          color: Colors.white38),
                      onTap: () => Navigator.of(context).pop(r.$1),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReactionPulseBar extends StatelessWidget {
  final String hostId;

  const _ReactionPulseBar({required this.hostId});

  static const int _bucketSeconds = 2;
  static const int _bucketCount = 20; // 40 seconds of history

  @override
  Widget build(BuildContext context) {
    final DateTime windowStart = DateTime.now()
        .subtract(Duration(seconds: _bucketSeconds * _bucketCount));

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('liveStreams')
          .doc(hostId)
          .collection('reactions')
          .where('createdAt', isGreaterThan: Timestamp.fromDate(windowStart))
          .snapshots(),
      builder: (context, snapshot) {
        final List<QueryDocumentSnapshot> docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) return const SizedBox.shrink();

        final List<int> buckets = List.filled(_bucketCount, 0);
        final DateTime now = DateTime.now();
        for (final doc in docs) {
          final Timestamp? ts =
              (doc.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
          if (ts == null) continue;
          final int secondsAgo = now.difference(ts.toDate()).inSeconds;
          final int bucketFromEnd = secondsAgo ~/ _bucketSeconds;
          final int index = _bucketCount - 1 - bucketFromEnd;
          if (index >= 0 && index < _bucketCount) buckets[index]++;
        }

        final int maxCount = buckets.reduce((a, b) => a > b ? a : b);
        if (maxCount == 0) return const SizedBox.shrink();

        return Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black38,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (int i = 0; i < _bucketCount; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 4 + (buckets[i] / maxCount) * 22,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: buckets[i] == maxCount && maxCount > 1
                            ? const LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Color(0xFF2E6BFF),
                                  Color(0xFF35E1F2),
                                ],
                              )
                            : null,
                        color: buckets[i] == maxCount && maxCount > 1
                            ? null
                            : Colors.white54,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// Screen a viewer uses to watch someone else's live stream. Joins the
// same LiveKit room as an audience member (camera/mic off).
class LiveViewerScreen extends StatefulWidget {
  final String hostId;
  final String hostName;
  final String hostPhoto;
  final String roomName;
  final String title;

  const LiveViewerScreen({
    super.key,
    required this.hostId,
    required this.hostName,
    required this.hostPhoto,
    required this.roomName,
    this.title = '',
  });

  @override
  State<LiveViewerScreen> createState() => _LiveViewerScreenState();
}

class _LiveViewerScreenState extends State<LiveViewerScreen> {
  Room? _room;
  EventsListener<RoomEvent>? _listener;
  VideoTrack? _hostVideoTrack;
  StreamSubscription<DocumentSnapshot>? _statusSub;

  bool _connecting = true;
  bool _ended = false;
  String? _error;
  // 5 Dec 2026 (Live safety L2): my report for this live was sent.
  bool _reported = false;
  bool _reporting = false;
  // 5 Dec 2026: weak network on the host's side or mine (LiveKit's
  // connection quality) - shown so a blurry picture has a reason.
  bool _hostWeak = false;
  bool _meWeak = false;

  String get _myId => FirebaseAuth.instance.currentUser?.uid ?? '';

  // 5 Dec 2026 (Live safety L2 + L3): ⚑ -> pick a reason -> POST
  // /live-report. The Worker keeps it for Ko; enough "Nudity / sexual" or
  // "child" reports from different viewers end the live by themselves.
  Future<void> _reportLive() async {
    if (_reporting) return;
    final messenger = ScaffoldMessenger.of(context);
    if (_reported) {
      messenger.showSnackBar(const SnackBar(
        content: Text('You already reported this live. Thanks for helping '
            'keep Fly safe.'),
      ));
      return;
    }
    final String? reason = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _LiveReportSheet(),
    );
    if (reason == null || !mounted) return;
    setState(() => _reporting = true);
    bool ok = false;
    try {
      final http.Response res = await http
          .post(
            Uri.parse('$kTokenServerUrl/live-report'),
            headers: {
              ...await workerAuthHeaders(),
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'hostId': widget.hostId, 'reason': reason}),
          )
          .timeout(const Duration(seconds: 20));
      ok = res.statusCode == 200;
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _reporting = false;
      if (ok) _reported = true;
    });
    messenger.showSnackBar(SnackBar(
      content: Text(ok
          ? 'Thanks for reporting. Fly will look at this live.'
          : "Couldn't send your report. Check your connection and try "
              'again.'),
    ));
  }

  @override
  void initState() {
    super.initState();
    // Don't let the phone dim/lock while watching a live stream.
    WakelockPlus.enable();
    _join();
    _watchStatus();
  }

  void _watchStatus() {
    _statusSub = FirebaseFirestore.instance
        .collection('liveStreams')
        .doc(widget.hostId)
        .snapshots()
        .listen((doc) {
      final data = doc.data();
      if (!doc.exists || data?['status'] != 'live') {
        if (mounted && !_ended) {
          setState(() => _ended = true);
        }
      }
    });
  }

  Future<void> _join() async {
    // 2 Dec 2026 (B1): LiveKit participant name - never from my email
    // (other people in the room can see it).
    const String myName = 'Viewer';

    final details = await _fetchLiveKitConnectionDetails(
      roomName: widget.roomName,
      participantName: myName,
    );

    if (details == null || details['token'] == null) {
      setState(() {
        _connecting = false;
        _error = 'Could not join the live stream.';
      });
      return;
    }

    try {
      final room = Room();
      final listener = room.createListener();
      listener
        ..on<TrackSubscribedEvent>((event) => _refreshHostTrack())
        ..on<TrackUnsubscribedEvent>((event) => _refreshHostTrack())
        ..on<ParticipantDisconnectedEvent>((event) {
          if (mounted) setState(() => _ended = true);
        })
        ..on<ParticipantConnectionQualityUpdatedEvent>((event) {
          if (!mounted) return;
          final bool weak = event.connectionQuality == ConnectionQuality.poor ||
              event.connectionQuality == ConnectionQuality.lost;
          setState(() {
            if (event.participant is LocalParticipant) {
              _meWeak = weak;
            } else {
              _hostWeak = weak;
            }
          });
        });

      await room.connect(details['url']!, details['token']!);
      await room.localParticipant?.setCameraEnabled(false);
      await room.localParticipant?.setMicrophoneEnabled(false);

      if (!mounted) return;
      setState(() {
        _room = room;
        _listener = listener;
        _connecting = false;
      });
      _refreshHostTrack();

      // Mark myself as a viewer so the host sees the count go up
      if (_myId.isNotEmpty) {
        await FirebaseFirestore.instance
            .collection('liveStreams')
            .doc(widget.hostId)
            .collection('viewers')
            .doc(_myId)
            .set({'joinedAt': FieldValue.serverTimestamp()});
      }
    } catch (e) {
      setState(() {
        _connecting = false;
        _error = 'Could not join the live stream:\n$e';
      });
    }
  }

  void _refreshHostTrack() {
    final room = _room;
    if (room == null) return;
    VideoTrack? track;
    for (final participant in room.remoteParticipants.values) {
      for (final pub in participant.videoTrackPublications) {
        if (pub.track != null) {
          track = pub.track as VideoTrack;
          // 4 Dec 2026: ask the server for the sharpest layer (it still
          // drops to a smaller one by itself if my network can't keep up).
          pub.setVideoQuality(VideoQuality.HIGH);
          break;
        }
      }
      if (track != null) break;
    }
    if (mounted) setState(() => _hostVideoTrack = track);
  }

  Future<void> _leave() async {
    _statusSub?.cancel();
    if (_myId.isNotEmpty) {
      FirebaseFirestore.instance
          .collection('liveStreams')
          .doc(widget.hostId)
          .collection('viewers')
          .doc(_myId)
          .delete()
          .catchError((_) {});
    }
    await _room?.disconnect();
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _statusSub?.cancel();
    _listener?.dispose();
    _room?.disconnect();
    if (_myId.isNotEmpty) {
      FirebaseFirestore.instance
          .collection('liveStreams')
          .doc(widget.hostId)
          .collection('viewers')
          .doc(_myId)
          .delete()
          .catchError((_) {});
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_ended)
            const Center(
              child: Text('This live stream has ended',
                  style: TextStyle(color: Colors.white)),
            )
          else if (_connecting)
            const Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            )
          else if (_error != null)
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: SelectableText(_error!,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center),
              ),
            )
          else if (_hostVideoTrack != null)
            VideoTrackRenderer(_hostVideoTrack!)
          else
            const Center(
              child: Text('Waiting for host video...',
                  style: TextStyle(color: Colors.white54)),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.grey[850],
                    backgroundImage: widget.hostPhoto.isNotEmpty
                        ? NetworkImage(widget.hostPhoto)
                        : null,
                    child: widget.hostPhoto.isEmpty
                        ? Text(
                            widget.hostName.isNotEmpty
                                ? widget.hostName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(color: Colors.white),
                          )
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'LIVE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                widget.hostName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        if (widget.title.isNotEmpty)
                          Text(
                            widget.title,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                        if (!_ended && _error == null && (_meWeak || _hostWeak))
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: _WeakNetChip(
                              label: _meWeak
                                  ? 'Your connection is weak'
                                  : "Host's connection is weak",
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!_ended && !_connecting && _error == null) ...[
                    GestureDetector(
                      onTap: _reportLive,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: _reporting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Icon(
                                _reported ? Icons.flag : Icons.flag_outlined,
                                color:
                                    _reported ? Colors.redAccent : Colors.white,
                                size: 20,
                              ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  GestureDetector(
                    onTap: _leave,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_ended)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton(
                  onPressed: _leave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                  ),
                  child: const Text('Close'),
                ),
              ),
            ),
          if (!_connecting && !_ended && _error == null)
            LiveInteractionLayer(hostId: widget.hostId),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// "Who's live now" bar (shown in the home feed)
// ---------------------------------------------------------------------

class LiveBadgeBar extends StatelessWidget {
  const LiveBadgeBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('liveStreams')
          .where('status', isEqualTo: 'live')
          .snapshots(),
      builder: (context, liveSnapshot) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('liveStreams')
              .where('status', isEqualTo: 'ended')
              .where(
                'endedAt',
                isGreaterThan: Timestamp.fromDate(
                  DateTime.now().subtract(const Duration(hours: 24)),
                ),
              )
              .snapshots(),
          builder: (context, endedSnapshot) {
            final liveDocs = liveSnapshot.data?.docs ?? [];
            final endedDocs = endedSnapshot.data?.docs ?? [];
            if (liveDocs.isEmpty && endedDocs.isEmpty) {
              return const SizedBox.shrink();
            }

            // Live ones first, then recently-ended ones (as recaps)
            final List<_LiveBarEntry> entries = [
              ...liveDocs.map((d) => _LiveBarEntry(doc: d, isLive: true)),
              ...endedDocs.map((d) => _LiveBarEntry(doc: d, isLive: false)),
            ];

            return SizedBox(
              height: 92,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final data = entry.doc.data() as Map<String, dynamic>;
                  final String hostId = data['hostId'] ?? '';
                  final String hostName = data['hostName'] ?? 'Someone';
                  final String hostPhoto = data['hostPhoto'] ?? '';
                  final String roomName = data['roomName'] ?? '';
                  final String title = data['title'] ?? '';

                  return GestureDetector(
                    onTap: () {
                      if (entry.isLive) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveViewerScreen(
                              hostId: hostId,
                              hostName: hostName,
                              hostPhoto: hostPhoto,
                              roomName: roomName,
                              title: title,
                            ),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveRecapScreen(
                              hostId: hostId,
                              hostName: hostName,
                              hostPhoto: hostPhoto,
                              title: title,
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: 68,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: entry.isLive
                                  ? const LinearGradient(
                                      colors: [Colors.redAccent, Colors.orange],
                                    )
                                  : LinearGradient(
                                      colors: [
                                        Colors.grey[600]!,
                                        Colors.grey[800]!
                                      ],
                                    ),
                            ),
                            child: CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.grey[850],
                              backgroundImage: hostPhoto.isNotEmpty
                                  ? NetworkImage(hostPhoto)
                                  : null,
                              child: hostPhoto.isEmpty
                                  ? Text(
                                      hostName.isNotEmpty
                                          ? hostName[0].toUpperCase()
                                          : '?',
                                      style:
                                          const TextStyle(color: Colors.white),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color:
                                  entry.isLive ? Colors.red : Colors.grey[700],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              entry.isLive ? 'LIVE' : 'ENDED',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _LiveBarEntry {
  final QueryDocumentSnapshot doc;
  final bool isLive;

  _LiveBarEntry({required this.doc, required this.isLive});
}

// ---------------------------------------------------------------------
// Live comments + reactions overlay (used by both host and viewer)
// ---------------------------------------------------------------------

// Shared quick-reaction emoji set for live streams
const List<String> kLiveReactions = ['❤️', '😂', '😮', '👏', '🔥'];

// Comment input + scrolling comment feed + reaction button + flying
// reaction animations. Dropped into both GoLiveScreen and
// LiveViewerScreen so hosts and viewers see the same engagement.
class LiveInteractionLayer extends StatefulWidget {
  final String hostId;

  const LiveInteractionLayer({super.key, required this.hostId});

  @override
  State<LiveInteractionLayer> createState() => _LiveInteractionLayerState();
}

class _LiveInteractionLayerState extends State<LiveInteractionLayer> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocus = FocusNode();
  // True while a live comment is being checked (ModerationService, 21 Oct
  // 2026) before it is sent - the send button shows a spinner.
  final ValueNotifier<bool> _sending = ValueNotifier<bool>(false);
  final List<_LiveFlyingReaction> _flyingReactions = [];
  StreamSubscription<QuerySnapshot>? _reactionSub;
  bool _firstReactionSnapshot = true;
  int _nextReactionId = 0;

  // 4 Dec 2026: my name + photo for my live comments, read once.
  String? _myName;
  String _myPhoto = '';

  final List<LiveFlyingGift> _flyingGifts = [];
  StreamSubscription<QuerySnapshot>? _giftSub;
  bool _firstGiftSnapshot = true;
  int _nextGiftId = 0;

  @override
  void initState() {
    super.initState();
    _listenForReactions();
    _listenForGifts();
  }

  // Watches for reactions from ANYONE in the live (host + all viewers) so
  // everybody sees the same hearts/emojis fly, not just their own taps.
  void _listenForReactions() {
    _reactionSub = FirebaseFirestore.instance
        .collection('liveStreams')
        .doc(widget.hostId)
        .collection('reactions')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
      if (_firstReactionSnapshot) {
        _firstReactionSnapshot = false;
        return;
      }
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data() as Map<String, dynamic>?;
          _addFlyingReaction(data?['emoji'] as String? ?? '❤️');
        }
      }
    });
  }

  void _addFlyingReaction(String emoji) {
    if (!mounted) return;
    final int id = _nextReactionId++;
    final reaction = _LiveFlyingReaction(
      id: id,
      emoji: emoji,
      startX: (id % 5) * 12.0,
    );
    setState(() => _flyingReactions.add(reaction));
  }

  void _removeFlyingReaction(int id) {
    if (mounted) {
      setState(() => _flyingReactions.removeWhere((r) => r.id == id));
    }
  }

  // Watches for gifts sent by ANYONE in the live, same pattern as
  // reactions above, so every gift banner shows for the whole audience,
  // not just the sender.
  void _listenForGifts() {
    _giftSub = FirebaseFirestore.instance
        .collection('liveStreams')
        .doc(widget.hostId)
        .collection('gifts')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
      if (_firstGiftSnapshot) {
        _firstGiftSnapshot = false;
        return;
      }
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data() as Map<String, dynamic>?;
          _addFlyingGift(
            emoji: data?['emoji'] as String? ?? '🎁',
            giftName: data?['giftName'] as String? ?? 'Gift',
            senderName: data?['senderName'] as String? ?? 'Someone',
          );
        }
      }
    });
  }

  void _addFlyingGift({
    required String emoji,
    required String giftName,
    required String senderName,
  }) {
    if (!mounted) return;
    final int id = _nextGiftId++;
    setState(() => _flyingGifts.add(LiveFlyingGift(
          id: id,
          emoji: emoji,
          giftName: giftName,
          senderName: senderName,
        )));
  }

  void _removeFlyingGift(int id) {
    if (mounted) {
      setState(() => _flyingGifts.removeWhere((g) => g.id == id));
    }
  }

  void _openGiftPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      isScrollControlled: true,
      builder: (ctx) => GiftPickerSheet(hostId: widget.hostId),
    );
  }

  void _openTopSupporters() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      builder: (ctx) => TopSupportersSheet(hostId: widget.hostId),
    );
  }

  Future<void> _sendReaction(String emoji) async {
    // Show it locally right away so it feels instant, then write it so
    // everyone else sees it too.
    _addFlyingReaction(emoji);
    final user = FirebaseAuth.instance.currentUser;
    try {
      await FirebaseFirestore.instance
          .collection('liveStreams')
          .doc(widget.hostId)
          .collection('reactions')
          .add({
        'emoji': emoji,
        'userId': user?.uid ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Reactions are best-effort, fine to drop if this fails
    }
  }

  Future<void> _sendComment() async {
    final String text = _commentController.text.trim();
    if (text.isEmpty || _sending.value) return;

    // Checked BEFORE it is sent, so a bad comment never shows on anyone's
    // live screen (on-device word list + the Worker, ~0.2 s).
    _sending.value = true;
    final ModerationResult check =
        await ModerationService.checkText(text, ModerationKind.liveComment);
    if (!mounted) return;
    _sending.value = false;
    if (!check.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(check.message!)),
      );
      return;
    }
    _commentController.clear();

    final user = FirebaseAuth.instance.currentUser;
    // 2 Dec 2026 (B1): never a name made from my email.
    // 4 Dec 2026: + my photo (shown next to my comment), read once.
    if (_myName == null) {
      String name = 'Fly user';
      try {
        final profile = await FirebaseFirestore.instance
            .collection('users')
            .doc(user?.uid)
            .get();
        final data = profile.data();
        name = (data?['displayName'] as String?)?.trim().isNotEmpty == true
            ? data!['displayName']
            : name;
        _myPhoto = (data?['photoUrl'] as String?) ?? '';
      } catch (_) {
        // Keep fallback name
      }
      _myName = name;
    }
    final String name = _myName!;

    try {
      await FirebaseFirestore.instance
          .collection('liveStreams')
          .doc(widget.hostId)
          .collection('comments')
          .add({
        'userId': user?.uid ?? '',
        'userName': name,
        'userPhoto': _myPhoto,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      // Keep the keyboard up so several comments can be sent in a row.
      if (mounted) _commentFocus.requestFocus();
    } catch (e) {
      // Don't fail silently - a swallowed error here just looks like
      // "the send button does nothing".
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not send comment: $e')),
        );
        // Put the text back so it isn't lost.
        _commentController.text = text;
      }
    }
  }

  @override
  void dispose() {
    _reactionSub?.cancel();
    _giftSub?.cancel();
    _commentController.dispose();
    _commentFocus.dispose();
    _sending.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 4 Dec 2026: comments fly up through the lower ~third of the screen.
    final double commentHeight = MediaQuery.of(context).size.height * 0.34;
    return Stack(
      children: [
        ..._flyingReactions.map((r) {
          return Positioned(
            right: 24,
            bottom: 130,
            child: _LiveFlyingReactionWidget(
              key: ValueKey(r.id),
              data: r,
              onComplete: () => _removeFlyingReaction(r.id),
            ),
          );
        }),
        // Gift banners stack just above the reactions/comment area, most
        // recent at the bottom, so several gifts in quick succession
        // don't overlap illegibly.
        Positioned(
          left: 12,
          right: 12,
          bottom: commentHeight + 90,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _flyingGifts.map((g) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: LiveFlyingGiftWidget(
                  key: ValueKey(g.id),
                  data: g,
                  onComplete: () => _removeFlyingGift(g.id),
                ),
              );
            }).toList(),
          ),
        ),
        // 4 Dec 2026: was top 8 - it lay right ON the host's / viewer's X
        // button, so tapping X opened Top supporters and the live couldn't
        // be closed. Now just below the top bar.
        Positioned(
          top: 60,
          right: 12,
          child: SafeArea(
            bottom: false,
            child: GestureDetector(
              onTap: _openTopSupporters,
              child: const CoinBalanceBadge(),
            ),
          ),
        ),
        Positioned(
          left: 12,
          right: 64,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LiveCommentStream(
                    hostId: widget.hostId,
                    height: commentHeight,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.only(
                        left: 14, right: 4, top: 4, bottom: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentController,
                            focusNode: _commentFocus,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: 'Say something...',
                              hintStyle: TextStyle(color: Colors.white54),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendComment(),
                          ),
                        ),
                        // Explicit send button - don't depend on the
                        // keyboard exposing a "send" key, since many
                        // keyboards show a newline key instead. Drawn as
                        // a solid filled circle so it stays visible over
                        // a bright video background.
                        ValueListenableBuilder<bool>(
                          valueListenable: _sending,
                          builder: (context, sending, _) =>
                              ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _commentController,
                            builder: (context, value, _) {
                              final bool canSend =
                                  value.text.trim().isNotEmpty && !sending;
                              return GestureDetector(
                                onTap: canSend ? _sendComment : null,
                                child: Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: canSend
                                        ? Colors.redAccent
                                        : Colors.white24,
                                  ),
                                  child: sending
                                      ? const Padding(
                                          padding: EdgeInsets.all(10),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.send_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 12,
          bottom: 76,
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                GestureDetector(
                  onTap: _openGiftPicker,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Text('🎁', style: TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _sendReaction('❤️'),
                  onLongPress: () => _showReactionPicker(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite,
                        color: Colors.redAccent, size: 24),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showReactionPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: kLiveReactions.map((emoji) {
              return GestureDetector(
                onTap: () {
                  Navigator.pop(ctx);
                  _sendReaction(emoji);
                },
                child: Text(emoji, style: const TextStyle(fontSize: 32)),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// 4 Dec 2026: "take-off" live comments
// ---------------------------------------------------------------------
// Each new comment boards at the bottom (photo + name + text), climbs as
// newer ones arrive, fades out towards the middle of the screen, and
// after ~9 s takes off up and to the right like a plane - so the video
// stays clear and the chat never turns into a wall of text. The host's
// own comments get a purple bubble and a HOST tag.
class _LiveComment {
  final String id;
  final String userId;
  final String name;
  final String photo;
  final String text;

  const _LiveComment({
    required this.id,
    required this.userId,
    required this.name,
    required this.photo,
    required this.text,
  });
}

class _LiveCommentStream extends StatefulWidget {
  final String hostId;
  final double height;

  const _LiveCommentStream({required this.hostId, required this.height});

  @override
  State<_LiveCommentStream> createState() => _LiveCommentStreamState();
}

class _LiveCommentStreamState extends State<_LiveCommentStream> {
  static const int _maxOnScreen = 10;
  final List<_LiveComment> _items = [];
  final Set<String> _seen = {};
  StreamSubscription<QuerySnapshot>? _sub;
  bool _first = true;

  @override
  void initState() {
    super.initState();
    unawaited(_listen());
  }

  // 5 Dec 2026 (Ko: every new live showed the comments of the OLD live -
  // they all live under the same liveStreams/{hostId}/comments): only
  // comments written since THIS live started.
  Future<void> _listen() async {
    final DocumentReference<Map<String, dynamic>> liveRef =
        FirebaseFirestore.instance.collection('liveStreams').doc(widget.hostId);
    DateTime since = DateTime.now().subtract(const Duration(seconds: 30));
    try {
      final doc = await liveRef.get().timeout(const Duration(seconds: 10));
      final Object? ts = doc.data()?['startedAt'];
      if (ts is Timestamp) since = ts.toDate();
    } catch (_) {
      // Keep "the last 30 s" - better no old comments than old ones.
    }
    if (!mounted) return;
    _sub = liveRef
        .collection('comments')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .orderBy('createdAt', descending: true)
        .limit(8)
        .snapshots()
        .listen(_onSnapshot, onError: (_) {});
  }

  void _onSnapshot(QuerySnapshot snap) {
    if (_first) {
      _first = false;
      // Just joined: show the last few so the chat isn't empty, oldest first.
      for (final doc in snap.docs.take(4).toList().reversed) {
        _add(doc);
      }
      return;
    }
    for (final change in snap.docChanges) {
      if (change.type == DocumentChangeType.added) _add(change.doc);
    }
  }

  void _add(DocumentSnapshot doc) {
    if (!mounted || _seen.contains(doc.id)) return;
    _seen.add(doc.id);
    final Map<String, dynamic> d =
        (doc.data() as Map<String, dynamic>?) ?? const {};
    final String text = (d['text'] as String?)?.trim() ?? '';
    if (text.isEmpty) return;
    final String name = (d['userName'] as String?)?.trim() ?? '';
    setState(() {
      _items.add(_LiveComment(
        id: doc.id,
        userId: (d['userId'] as String?) ?? '',
        name: name.isEmpty ? 'Fly user' : name,
        photo: (d['userPhoto'] as String?) ?? '',
        text: text,
      ));
      if (_items.length > _maxOnScreen) _items.removeAt(0);
    });
  }

  void _remove(String id) {
    if (mounted) setState(() => _items.removeWhere((c) => c.id == id));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      // Fades the climbing comments out towards the top of the area.
      child: ShaderMask(
        shaderCallback: (Rect r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.white, Colors.white],
          stops: [0.0, 0.45, 1.0],
        ).createShader(r),
        blendMode: BlendMode.dstIn,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.bottomLeft,
            minHeight: 0,
            maxHeight: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in _items)
                  _TakeOffCommentBubble(
                    key: ValueKey(c.id),
                    comment: c,
                    isHost: c.userId == widget.hostId,
                    onDone: () => _remove(c.id),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TakeOffCommentBubble extends StatefulWidget {
  final _LiveComment comment;
  final bool isHost;
  final VoidCallback onDone;

  const _TakeOffCommentBubble({
    super.key,
    required this.comment,
    required this.isHost,
    required this.onDone,
  });

  @override
  State<_TakeOffCommentBubble> createState() => _TakeOffCommentBubbleState();
}

class _TakeOffCommentBubbleState extends State<_TakeOffCommentBubble>
    with SingleTickerProviderStateMixin {
  // Whole life of one comment on screen.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 9000),
  );
  // Boarding (0 - 0.45 s): slides up a little and fades in.
  late final Animation<double> _inT = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.05, curve: Curves.easeOutBack),
  );
  // Take-off (last ~1.1 s): up and to the right, tilting, fading out.
  late final Animation<double> _outT = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.88, 1.0, curve: Curves.easeInCubic),
  );

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _LiveComment c = widget.comment;
    final Widget bubble = Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: const Color(0xFF2A2A3A),
            backgroundImage: c.photo.isNotEmpty ? NetworkImage(c.photo) : null,
            child: c.photo.isEmpty
                ? Text(c.name.characters.first.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold))
                : null,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 250),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: widget.isHost
                    ? const Color(0xFF9C4DFF).withValues(alpha: 0.45)
                    : Colors.black.withValues(alpha: 0.38),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border.all(
                  color: widget.isHost
                      ? const Color(0xFFFF4B6E).withValues(alpha: 0.6)
                      : Colors.white.withValues(alpha: 0.10),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFB8C7FF),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (widget.isHost) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [
                              Color(0xFFFF4B6E),
                              Color(0xFF9C4DFF),
                            ]),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('HOST',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    c.text,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 13.5, height: 1.25),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return AnimatedBuilder(
      animation: _c,
      child: bubble,
      builder: (context, child) {
        final double inV = _inT.value;
        final double outV = _outT.value;
        final double opacity =
            (inV.clamp(0.0, 1.0) * (1.0 - outV)).clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(outV * 60, (1 - inV) * 18 - outV * 70),
            child: Transform.rotate(
              angle: -0.08 * outV,
              alignment: Alignment.bottomLeft,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _LiveFlyingReaction {
  final int id;
  final String emoji;
  final double startX;

  _LiveFlyingReaction({
    required this.id,
    required this.emoji,
    required this.startX,
  });
}

// Animates one reaction emoji floating upward while fading out, mirroring
// the flying-emoji effect used on regular video posts.
class _LiveFlyingReactionWidget extends StatefulWidget {
  final _LiveFlyingReaction data;
  final VoidCallback onComplete;

  const _LiveFlyingReactionWidget({
    super.key,
    required this.data,
    required this.onComplete,
  });

  @override
  State<_LiveFlyingReactionWidget> createState() =>
      _LiveFlyingReactionWidgetState();
}

class _LiveFlyingReactionWidgetState extends State<_LiveFlyingReactionWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double t = _controller.value;
        final double offsetY = -260 * t;
        final double offsetX = widget.data.startX * (1 - t);
        final double opacity = t < 0.7 ? 1.0 : (1.0 - (t - 0.7) / 0.3);
        final double scale = 0.6 + 0.6 * t;

        return Transform.translate(
          offset: Offset(offsetX, offsetY),
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: Text(widget.data.emoji, style: const TextStyle(fontSize: 28)),
    );
  }
}

// ---------------------------------------------------------------------
// Recap screen for a live that has ended
// ---------------------------------------------------------------------

// NOTE: Fly doesn't record live video (that needs LiveKit Cloud's paid
// Egress feature plus a backend to call it securely, neither of which
// this project has set up). So instead of the video, an ended live keeps
// its title, host info, and full comment thread visible here.
class LiveRecapScreen extends StatelessWidget {
  final String hostId;
  final String hostName;
  final String hostPhoto;
  final String title;

  const LiveRecapScreen({
    super.key,
    required this.hostId,
    required this.hostName,
    required this.hostPhoto,
    this.title = '',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text('Live ended', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey[850],
                  backgroundImage:
                      hostPhoto.isNotEmpty ? NetworkImage(hostPhoto) : null,
                  child: hostPhoto.isEmpty
                      ? Text(
                          hostName.isNotEmpty ? hostName[0].toUpperCase() : '?',
                          style: const TextStyle(color: Colors.white),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hostName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      if (title.isNotEmpty)
                        Text(title,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Video replay isn\'t available for this live yet - here\'s '
                'what people said during it:',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('liveStreams')
                  .doc(hostId)
                  .collection('comments')
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snap) {
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                    child: Text('No comments on this live',
                        style: TextStyle(color: Colors.grey)),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${data['userName'] ?? 'Someone'}  ',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextSpan(
                              text: data['text'] ?? '',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
