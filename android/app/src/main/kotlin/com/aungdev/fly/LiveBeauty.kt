package com.aungdev.fly

// 4 Dec 2026 - Live beauty (Ko: "as soon as the live starts, the face
// looks smooth, pretty and fair - no list of options").
//
// The same GPUPixel engine as the Record camera (BeautyLab.kt), but put
// INSIDE the live video: flutter_webrtc (1.6.0) lets an app add a frame
// processor to a local camera track
// (com.cloudwebrtc.webrtc.video.LocalVideoTrack.ExternalVideoFrameProcessing).
// Every camera frame of the live goes:
//   VideoFrame -> toI420 -> packed I420 bytes
//   -> GPUPixelSourceRawData (FRAME_TYPE_YUVI420) -> BeautyFace filter
//      (skin_smoothing + whiteness, no face landmarks needed)
//   -> GPUPixelSinkRawData.GetI420Buffer -> JavaI420Buffer -> new VideoFrame
// so the host's own preview, the viewers AND the Live AI check
// (captureFrame) all get the beautified picture.
//
// 4 Dec 2026 (Ko, 2nd ask): "fair skin, lots of light - even in a dark
// room the face should look bright for the viewers". So after the beauty
// the brightness (Y plane) goes through a gamma curve that follows the
// room: the darker the picture (average Y of the camera frame), the
// stronger the lift (gamma down to 0.62 - a clear lift in the shadows);
// in a bright room only a small lift (0.9). Smoothed over frames so it
// never jumps. Done here in Kotlin with a 256-byte lookup table - NOT with
// another GPUPixel filter (a non-beauty GPUPixel filter crashed the Record
// camera on 13 Nov, see AI_CONTEXT).
//
// Channel "fly/live_beauty":
//   enable {trackId, smooth 0..1, white 0..1} -> true / false (track not found)
//   disable
// Any error on a frame -> the beauty switches itself off for that live
// (failed = true) and the plain camera picture goes out - a live never
// breaks because of the beauty.

import android.app.Activity
import android.util.Log
import com.cloudwebrtc.webrtc.FlutterWebRTCPlugin
import com.cloudwebrtc.webrtc.video.LocalVideoTrack
import com.pixpark.gpupixel.GPUPixel
import com.pixpark.gpupixel.GPUPixelFilter
import com.pixpark.gpupixel.GPUPixelSinkRawData
import com.pixpark.gpupixel.GPUPixelSourceRawData
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.webrtc.JavaI420Buffer
import org.webrtc.VideoFrame
import java.nio.ByteBuffer

object LiveBeautyRegistrar {
    fun register(activity: Activity, engine: FlutterEngine) {
        val beauty = LiveBeauty(activity)
        MethodChannel(engine.dartExecutor.binaryMessenger, "fly/live_beauty")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enable" -> {
                        val id = call.argument<String>("trackId") ?: ""
                        val smooth = (call.argument<Double>("smooth") ?: 0.7).toFloat()
                        val white = (call.argument<Double>("white") ?: 0.16).toFloat()
                        result.success(beauty.enable(id, smooth, white))
                    }
                    "disable" -> {
                        beauty.disable()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}

class LiveBeauty(private val activity: Activity) :
    LocalVideoTrack.ExternalVideoFrameProcessing {

    private val tag = "LiveBeauty"

    private var track: LocalVideoTrack? = null
    @Volatile private var smooth = 0.7f
    @Volatile private var white = 0.16f
    @Volatile private var paramsDirty = true
    @Volatile private var failed = false

    // GPUPixel chain - created on the first frame (capture thread) and kept
    // for the next live (Destroy would have to run on that thread too).
    private var inited = false
    private var source: GPUPixelSourceRawData? = null
    private var filter: GPUPixelFilter? = null
    private var sink: GPUPixelSinkRawData? = null

    private var packed: ByteArray? = null

    // Light: current gamma (smoothed) and its lookup table.
    private var gamma = 0.9
    private var lutGamma = -1.0
    private val lut = ByteArray(256)
    private var lumaRow: ByteArray? = null
    // The frame we handed out last time: WebRTC keeps its own reference, so
    // ours is released when the next frame comes (or on disable).
    private var lastOut: VideoFrame? = null
    private var loggedSize = false

    // Too slow for this phone? Average time of one beauty frame (ms); if it
    // stays above SLOW_MS the beauty switches itself off for this live so
    // the video stays smooth (a smooth plain picture beats a choppy pretty
    // one).
    private var avgMs = 0.0
    private var frames = 0
    private val slowMs = 40.0

    fun enable(trackId: String, s: Float, w: Float): Boolean {
        val plugin = FlutterWebRTCPlugin.sharedSingleton ?: return false
        val t = plugin.getLocalTrack(trackId) as? LocalVideoTrack ?: return false
        smooth = s.coerceIn(0f, 1f)
        white = w.coerceIn(0f, 1f)
        paramsDirty = true
        if (track === t) return true
        track?.removeProcessor(this)
        releaseLast()
        failed = false
        t.addProcessor(this)
        track = t
        Log.i(tag, "enabled on $trackId (smooth $smooth, white $white)")
        return true
    }

    fun disable() {
        // removeProcessor waits for a running onFrame (same lock), so after
        // it nothing touches lastOut any more.
        track?.removeProcessor(this)
        track = null
        releaseLast()
    }

    private fun releaseLast() {
        try {
            lastOut?.release()
        } catch (_: Throwable) {
        }
        lastOut = null
    }

    override fun onFrame(frame: VideoFrame): VideoFrame {
        if (failed) return frame
        val t0 = System.nanoTime()
        try {
            if (!inited) {
                GPUPixel.Init(activity)
                val src = GPUPixelSourceRawData.Create()
                val f = GPUPixelFilter.Create(GPUPixelFilter.BEAUTY_FACE_FILTER)
                val snk = GPUPixelSinkRawData.Create()
                src.AddSink(f)
                f.AddSink(snk)
                source = src
                filter = f
                sink = snk
                inited = true
            }
            val src = source ?: return frame
            val f = filter ?: return frame
            val snk = sink ?: return frame
            if (paramsDirty) {
                f.SetProperty("skin_smoothing", smooth)
                f.SetProperty("whiteness", white)
                paramsDirty = false
            }

            val i420 = frame.buffer.toI420() ?: return frame
            val w = i420.width
            val h = i420.height
            val cw = (w + 1) / 2
            val ch = (h + 1) / 2
            val ySize = w * h
            val cSize = cw * ch
            val total = ySize + 2 * cSize
            var buf = packed
            if (buf == null || buf.size != total) {
                buf = ByteArray(total)
                packed = buf
            }
            try {
                copyPlaneOut(i420.dataY, i420.strideY, buf, 0, w, h)
                copyPlaneOut(i420.dataU, i420.strideU, buf, ySize, cw, ch)
                copyPlaneOut(i420.dataV, i420.strideV, buf, ySize + cSize, cw, ch)
            } finally {
                i420.release()
            }

            updateLight(buf, w, h)
            src.ProcessData(buf, w, h, w, GPUPixelSourceRawData.FRAME_TYPE_YUVI420)
            val out = snk.GetI420Buffer() ?: return frame
            if (snk.GetWidth() != w || snk.GetHeight() != h || out.size < total) {
                if (!loggedSize) {
                    loggedSize = true
                    Log.w(tag, "size mismatch: in ${w}x$h, out ${snk.GetWidth()}x${snk.GetHeight()} (${out.size} bytes)")
                }
                return frame
            }

            val jb = JavaI420Buffer.allocate(w, h)
            copyLumaWithLight(out, jb.dataY, jb.strideY, w, h)
            copyPlaneIn(out, ySize, jb.dataU, jb.strideU, cw, ch)
            copyPlaneIn(out, ySize + cSize, jb.dataV, jb.strideV, cw, ch)
            val result = VideoFrame(jb, frame.rotation, frame.timestampNs)
            releaseLast()
            lastOut = result
            val ms = (System.nanoTime() - t0) / 1_000_000.0
            avgMs = if (frames == 0) ms else avgMs * 0.95 + ms * 0.05
            frames++
            if (frames == 90 || frames % 300 == 0) {
                Log.i(tag, "beauty ${w}x$h avg ${"%.1f".format(avgMs)} ms/frame")
            }
            if (frames > 90 && avgMs > slowMs) {
                Log.w(tag, "too slow on this phone (${"%.1f".format(avgMs)} ms) - beauty off for this live")
                failed = true
            }
            return result
        } catch (t: Throwable) {
            Log.w(tag, "beauty off for this live: ${t.message}")
            failed = true
            return frame
        }
    }

    // Average brightness of the camera picture (every 16th pixel of every
    // 8th row is plenty) -> target gamma -> smoothed -> lookup table.
    private fun updateLight(y: ByteArray, w: Int, h: Int) {
        var sum = 0L
        var n = 0
        var row = 0
        while (row < h) {
            var i = row * w
            val end = i + w
            while (i < end) {
                sum += (y[i].toInt() and 0xFF)
                n++
                i += 16
            }
            row += 8
        }
        if (n == 0) return
        val mean = sum.toDouble() / n // 0..255
        // Dark (mean 40) -> 0.62, normal (mean 110+) -> 0.9. (0.55 lifted
        // the dark room's camera noise too much - looked less clear.)
        val target = when {
            mean <= 40.0 -> 0.62
            mean >= 110.0 -> 0.9
            else -> 0.62 + (mean - 40.0) / 70.0 * 0.28
        }
        gamma = gamma * 0.92 + target * 0.08
        if (Math.abs(gamma - lutGamma) > 0.01) {
            for (v in 0..255) {
                val o = 255.0 * Math.pow(v / 255.0, gamma)
                lut[v] = o.toInt().coerceIn(0, 255).toByte()
            }
            lutGamma = gamma
        }
    }

    private fun copyLumaWithLight(
        src: ByteArray, dst: ByteBuffer, stride: Int, w: Int, h: Int,
    ) {
        // Bright room (gamma ~0.9 = almost no change): skip the per-pixel
        // work and copy the rows as they are.
        if (lutGamma < 0 || lutGamma > 0.88) {
            copyPlaneIn(src, 0, dst, stride, w, h)
            return
        }
        var rowBuf = lumaRow
        if (rowBuf == null || rowBuf.size != w) {
            rowBuf = ByteArray(w)
            lumaRow = rowBuf
        }
        val d = dst.duplicate()
        val base = d.position()
        for (row in 0 until h) {
            val off = row * w
            for (x in 0 until w) {
                rowBuf[x] = lut[src[off + x].toInt() and 0xFF]
            }
            d.position(base + row * stride)
            d.put(rowBuf, 0, w)
        }
    }

    private fun copyPlaneOut(
        src: ByteBuffer, stride: Int, dst: ByteArray, off: Int, w: Int, h: Int,
    ) {
        val s = src.duplicate()
        val base = s.position()
        for (row in 0 until h) {
            s.position(base + row * stride)
            s.get(dst, off + row * w, w)
        }
    }

    private fun copyPlaneIn(
        src: ByteArray, off: Int, dst: ByteBuffer, stride: Int, w: Int, h: Int,
    ) {
        val d = dst.duplicate()
        val base = d.position()
        for (row in 0 until h) {
            d.position(base + row * stride)
            d.put(src, off + row * w, w)
        }
    }
}