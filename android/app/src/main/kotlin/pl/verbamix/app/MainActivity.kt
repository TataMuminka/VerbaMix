package pl.verbamix.app

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "pl.verbamix.app/native_bridge"
    private val clipboardClearDelay = 60_000L
    private val handler = Handler(Looper.getMainLooper())
    private var pendingClipboardClear: Runnable? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Keeps the generated password out of the recents thumbnail and blocks
        // screenshots and screen recording.
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE,
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getMaterialYouColors" -> {
                        if (Build.VERSION.SDK_INT < 31) {
                            result.success(null)
                        } else {
                            try {
                                result.success(toneIds.map { getColor(it) })
                            } catch (_: Throwable) {
                                result.success(null)
                            }
                        }
                    }
                    "copySensitive" -> {
                        val text = call.argument<String>("text")
                        if (text.isNullOrEmpty()) {
                            result.error("invalid_text", "Nothing to copy", null)
                        } else {
                            copySensitive(text)
                            result.success(null)
                        }
                    }
                    "clearClipboard" -> {
                        clearClipboard()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun clipboard(): ClipboardManager? =
        getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager

    /// Marks the clip as sensitive so Android 13+ hides its preview, and wipes
    /// it after a minute. When the app can read the clipboard and sees other
    /// content there, that content is left alone.
    private fun copySensitive(text: String) {
        val manager = clipboard()
        val clip = ClipData.newPlainText("VerbaMix password", text)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            clip.description.extras = PersistableBundle().apply {
                putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
            }
        }
        manager?.setPrimaryClip(clip)

        pendingClipboardClear?.let(handler::removeCallbacks)
        val task = Runnable {
            // On Android 10+ a background app cannot read the clipboard:
            // getPrimaryClip() returns null while the password is still there.
            // An unreadable clipboard therefore counts as ours and is cleared;
            // only content we can actually see is different is left alone.
            val current = manager?.primaryClip
            val stillOurs =
                current == null ||
                    (current.itemCount > 0 &&
                        current.getItemAt(0).text?.toString() == text)
            if (stillOurs) clearClipboard()
        }
        pendingClipboardClear = task
        handler.postDelayed(task, clipboardClearDelay)
    }

    private fun clearClipboard() {
        val manager = clipboard() ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            manager.clearPrimaryClip()
        } else {
            manager.setPrimaryClip(ClipData.newPlainText("", ""))
        }
    }

    private val toneIds = intArrayOf(
        android.R.color.system_accent1_1000,
        android.R.color.system_accent1_900,
        android.R.color.system_accent1_800,
        android.R.color.system_accent1_700,
        android.R.color.system_accent1_600,
        android.R.color.system_accent1_500,
        android.R.color.system_accent1_400,
        android.R.color.system_accent1_300,
        android.R.color.system_accent1_200,
        android.R.color.system_accent1_100,
        android.R.color.system_accent1_50,
        android.R.color.system_accent1_10,
        android.R.color.system_accent1_0,
        android.R.color.system_accent2_1000,
        android.R.color.system_accent2_900,
        android.R.color.system_accent2_800,
        android.R.color.system_accent2_700,
        android.R.color.system_accent2_600,
        android.R.color.system_accent2_500,
        android.R.color.system_accent2_400,
        android.R.color.system_accent2_300,
        android.R.color.system_accent2_200,
        android.R.color.system_accent2_100,
        android.R.color.system_accent2_50,
        android.R.color.system_accent2_10,
        android.R.color.system_accent2_0,
        android.R.color.system_accent3_1000,
        android.R.color.system_accent3_900,
        android.R.color.system_accent3_800,
        android.R.color.system_accent3_700,
        android.R.color.system_accent3_600,
        android.R.color.system_accent3_500,
        android.R.color.system_accent3_400,
        android.R.color.system_accent3_300,
        android.R.color.system_accent3_200,
        android.R.color.system_accent3_100,
        android.R.color.system_accent3_50,
        android.R.color.system_accent3_10,
        android.R.color.system_accent3_0,
        android.R.color.system_neutral1_1000,
        android.R.color.system_neutral1_900,
        android.R.color.system_neutral1_800,
        android.R.color.system_neutral1_700,
        android.R.color.system_neutral1_600,
        android.R.color.system_neutral1_500,
        android.R.color.system_neutral1_400,
        android.R.color.system_neutral1_300,
        android.R.color.system_neutral1_200,
        android.R.color.system_neutral1_100,
        android.R.color.system_neutral1_50,
        android.R.color.system_neutral1_10,
        android.R.color.system_neutral1_0,
        android.R.color.system_neutral2_1000,
        android.R.color.system_neutral2_900,
        android.R.color.system_neutral2_800,
        android.R.color.system_neutral2_700,
        android.R.color.system_neutral2_600,
        android.R.color.system_neutral2_500,
        android.R.color.system_neutral2_400,
        android.R.color.system_neutral2_300,
        android.R.color.system_neutral2_200,
        android.R.color.system_neutral2_100,
        android.R.color.system_neutral2_50,
        android.R.color.system_neutral2_10,
        android.R.color.system_neutral2_0,
    )
}
