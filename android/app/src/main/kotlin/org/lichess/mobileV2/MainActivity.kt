package org.lichess.mobileV2

import android.app.Activity
import android.app.ActivityManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Rect
import android.net.Uri
import android.os.Bundle
import android.util.Log
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.view.ViewCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.chromium.net.CronetEngine
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.charset.CharacterCodingException
import java.nio.charset.Charset
import java.nio.charset.CodingErrorAction
import kotlin.concurrent.thread

class MainActivity: FlutterActivity() {
  private val GESTURES_CHANNEL = "mobile.lichess.org/gestures_exclusion"
  private val SYSTEM_CHANNEL = "mobile.lichess.org/system"
  private val SHARE_CHANNEL = "mobile.lichess.org/share"
  private val SHARE_EVENTS_CHANNEL = "mobile.lichess.org/share/events"

  // Text the app was cold-started with, served once via the `getInitialText` method
  // call. Also holds a text shared while running if Flutter isn't listening yet.
  private var initialText: String? = null
  private var shareEventSink: EventChannel.EventSink? = null

  // The answer to the `openTextFile` method call, while the user picks a file.
  private var openFileResult: MethodChannel.Result? = null

  override fun onCreate(savedInstanceState: Bundle?) {
    installSplashScreen()
    preloadCronet()
    initialText = readTextFromIntent(intent)
    super.onCreate(savedInstanceState)
  }

  // The first Cronet engine of the process loads Cronet from the Play services, which takes about
  // 200 ms. The http clients build theirs synchronously on the Dart main thread, where that would
  // delay the first frame: load it here on another thread while the Flutter engine starts.
  private fun preloadCronet() {
    if (cronetPreloaded) return
    cronetPreloaded = true
    val appContext = applicationContext
    thread(name = "cronet-preload") {
      try {
        CronetEngine.Builder(appContext).build().shutdown()
      } catch (e: Throwable) {
        // The http client factory has its own fallback.
        Log.w("CronetPreload", "Could not preload Cronet", e)
      }
    }
  }

  // Deep links (study/puzzle/share/open-web, etc.) delivered while the app is already
  // running arrive here. Flutter's default handling leaves getIntent() pointing at the stale launch
  // intent, so app_links would read the wrong URI; setIntent() updates the activity's current intent
  // to the freshly received one so app_links surfaces it correctly. (OAuth callbacks no longer pass
  // through here — flutter_appauth captures them in its own RedirectUriReceiverActivity.)
  override fun onNewIntent(intent: Intent) {
    setIntent(intent)
    super.onNewIntent(intent)
    readTextFromIntent(intent)?.let { text ->
      val sink = shareEventSink
      if (sink != null) sink.success(text) else initialText = text
    }
  }

  // Reads the text of a shared file, or shared plain text.
  private fun readTextFromIntent(intent: Intent?): String? {
    if (intent?.action == Intent.ACTION_SEND) {
      val text = intent.getStringExtra(Intent.EXTRA_TEXT)
      if (!text.isNullOrBlank()) {
        return text
      }
    }
    val uri: Uri? = when (intent?.action) {
      Intent.ACTION_SEND -> {
        @Suppress("DEPRECATION")
        intent.getParcelableExtra(Intent.EXTRA_STREAM)
      }
      else -> null
    }
    return uri?.let {
      try {
        readText(it)
      } catch (e: Exception) {
        Log.w("ShareText", "Failed to read shared text", e)
        null
      }
    }
  }

  // Reads a text file in UTF-8, or in Shift_JIS as in most of the older KIF and CSA files.
  private fun readText(uri: Uri): String {
    val stream = contentResolver.openInputStream(uri) ?: throw IOException("No content")
    val bytes = stream.use {
      val buffer = ByteArray(MAX_FILE_SIZE + 1)
      var size = 0
      while (size < buffer.size) {
        val read = it.read(buffer, size, buffer.size - size)
        if (read < 0) break
        size += read
      }
      if (size > MAX_FILE_SIZE) throw IOException("The file is too big")
      buffer.copyOf(size)
    }
    return try {
      Charsets.UTF_8.newDecoder()
        .onMalformedInput(CodingErrorAction.REPORT)
        .onUnmappableCharacter(CodingErrorAction.REPORT)
        .decode(ByteBuffer.wrap(bytes))
        .toString()
    } catch (e: CharacterCodingException) {
      // Shift_JIS with the characters that Windows adds to it.
      String(bytes, Charset.forName("windows-31j"))
    }
  }

  private fun openTextFile(result: MethodChannel.Result) {
    // An earlier call can be left without an answer.
    openFileResult?.success(null)
    openFileResult = result
    // There is no type for KIF and CSA files, and the providers do not agree on the one they give.
    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
      .addCategory(Intent.CATEGORY_OPENABLE)
      .setType("*/*")
    try {
      startActivityForResult(intent, OPEN_FILE_REQUEST)
    } catch (e: ActivityNotFoundException) {
      openFileResult = null
      result.error("no_picker", e.message, null)
    }
  }

  override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
    if (requestCode != OPEN_FILE_REQUEST) {
      super.onActivityResult(requestCode, resultCode, data)
      return
    }
    val result = openFileResult ?: return
    openFileResult = null
    val uri = data?.data
    if (resultCode != Activity.RESULT_OK || uri == null) {
      result.success(null)
      return
    }
    // The file can be on a server.
    thread(name = "open-file") {
      try {
        val text = readText(uri)
        runOnUiThread { result.success(text) }
      } catch (e: Exception) {
        Log.w("OpenFile", "Failed to read the file", e)
        runOnUiThread { result.error("unreadable", e.message, null) }
      }
    }
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, GESTURES_CHANNEL).setMethodCallHandler {
      call, result ->
      if (call.method == "setSystemGestureExclusionRects") {
        val arguments = call.arguments as List<Map<String, Int>>
        val decodedRects = decodeExclusionRects(arguments)
        ViewCompat.setSystemGestureExclusionRects(activity.window.decorView, decodedRects)
        result.success(null)
      } else {
        result.notImplemented()
      }
    }

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SYSTEM_CHANNEL).setMethodCallHandler {
      call, result ->
      when (call.method) {
          "clearApplicationUserData" -> {
            val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            result.success(activityManager.clearApplicationUserData())
          }
          "getTotalRam" -> {
            val memoryInfo = getAvailableMemory()
            val totalMemInMb = memoryInfo.totalMem / 1048576L
            result.success(totalMemInMb.toInt())
          }
          // Returns the default browser's package and version, used to attribute login failures.
          "getDefaultBrowser" -> {
            result.success(getDefaultBrowserInfo())
          }
          // "getAvailableRam" -> {
          //   val memoryInfo = getAvailableMemory()
          //   val availMemInMb = memoryInfo.availMem / 1048576L
          //   result.success(availMemInMb.toInt())
          // }
          else -> {
            result.notImplemented()
          }
      }
    }

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SHARE_CHANNEL).setMethodCallHandler {
      call, result ->
      when (call.method) {
        "getInitialText" -> {
          result.success(initialText)
          initialText = null
        }
        "openTextFile" -> openTextFile(result)
        else -> result.notImplemented()
      }
    }

    EventChannel(flutterEngine.dartExecutor.binaryMessenger, SHARE_EVENTS_CHANNEL).setStreamHandler(
      object : EventChannel.StreamHandler {
        override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
          shareEventSink = events
        }

        override fun onCancel(arguments: Any?) {
          shareEventSink = null
        }
      }
    )
  }

private fun decodeExclusionRects(inputRects: List<Map<String, Int>>): List<Rect> =
    inputRects.mapNotNull { item ->
        val left = item["left"]
        val top = item["top"]
        val right = item["right"]
        val bottom = item["bottom"]

        // If any of these are null, the whole block returns null
        if (left != null && top != null && right != null && bottom != null) {
            Rect(left, top, right, bottom)
        } else {
            // Log a warning instead
            Log.w("RectDecoder", "Skipping malformed rect: $item")
            null
        }
    }

  private fun getAvailableMemory(): ActivityManager.MemoryInfo {
    val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
    return ActivityManager.MemoryInfo().also { memoryInfo ->
        activityManager.getMemoryInfo(memoryInfo)
    }
  }

  private fun getDefaultBrowserInfo(): Map<String, String?>? {
    return try {
      val pm = packageManager
      val browserIntent = Intent(Intent.ACTION_VIEW, Uri.parse("https://lishogi.org"))
      val resolveInfo = pm.resolveActivity(browserIntent, PackageManager.MATCH_DEFAULT_ONLY)
      val pkg = resolveInfo?.activityInfo?.packageName ?: return null
      val version = try {
        pm.getPackageInfo(pkg, 0).versionName
      } catch (e: Exception) {
        null
      }
      mapOf("package" to pkg, "version" to version)
    } catch (e: Exception) {
      null
    }
  }

  companion object {
    private var cronetPreloaded = false
    private const val OPEN_FILE_REQUEST = 7701
    private const val MAX_FILE_SIZE = 1024 * 1024
  }
}
