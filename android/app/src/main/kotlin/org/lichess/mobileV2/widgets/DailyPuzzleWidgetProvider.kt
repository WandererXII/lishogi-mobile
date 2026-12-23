package org.lichess.mobileV2.widgets

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.net.Uri
import android.os.Bundle
import android.os.SystemClock
import android.text.format.DateUtils
import android.util.Log
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.net.UnknownHostException
import kotlin.concurrent.thread
import org.lichess.mobileV2.R
import org.lichess.mobileV2.MainActivity


class DailyPuzzleWidgetProvider : AppWidgetProvider() {

  companion object {
    private const val ACTION_RETRY = "org.lichess.mobileV2.widgets.DAILY_PUZZLE_RETRY"
    private const val RETRY_DELAY_MILLIS = 60 * 60 * 1000L
    private const val FETCH_ATTEMPTS = 3
  }

  data class DailyPuzzle(
    val id: String,
    val position: ShogiPosition
  )

  // Since Android 15 the system cuts the network of an app idling in the background, and gives it
  // back only shortly after a broadcast wakes it up. An update that comes in before that fails
  // right away with an UnknownHostException, so retry it a few times before giving up.
  private fun fetchDailyPuzzleWithRetry(host: String): DailyPuzzle {
    var attempt = 1
    while (true) {
      try {
        return fetchDailyPuzzle(host)
      } catch (e: UnknownHostException) {
        if (attempt == FETCH_ATTEMPTS) throw e
        Log.w("DailyPuzzleWidget", "Network not ready (attempt $attempt), retrying: $e")
        Thread.sleep(attempt * 1000L)
        attempt++
      }
    }
  }

  // Throws on network, HTTP or JSON errors: there is always a daily puzzle, so a failure is an
  // error to show, not an empty state.
  private fun fetchDailyPuzzle(host: String): DailyPuzzle {
    val scheme = if (host.startsWith("localhost")) "http" else "https"
    val url = URL("$scheme://$host/api/puzzle/daily")

    val connection = url.openConnection() as HttpURLConnection
    connection.connectTimeout = 10000
    connection.readTimeout = 10000
    connection.setRequestProperty("Accept", "application/json")
    try {
      return connection.inputStream.use { stream ->
        val jsonString = stream.bufferedReader().use { it.readText() }
        val puzzle = JSONObject(jsonString).getJSONObject("puzzle")
        val position = ShogiPosition.parse(puzzle.getString("initialSfen"))
        // A puzzle from a game starts after a move of the opponent.
        val opponentMove = puzzle.optString("initialUsi")
        DailyPuzzle(
          id = puzzle.getString("id"),
          position = if (opponentMove.isEmpty()) position else position.play(opponentMove)
        )
      }
    } finally {
      connection.disconnect()
    }
  }

  override fun onReceive(context: Context, intent: Intent) {
    val pendingResult = goAsync()
    thread {
      try {
        if (intent.action == ACTION_RETRY) {
          val appWidgetManager = AppWidgetManager.getInstance(context)
          val appWidgetIds = appWidgetManager.getAppWidgetIds(
            ComponentName(context, DailyPuzzleWidgetProvider::class.java)
          )
          onUpdate(context, appWidgetManager, appWidgetIds)
        } else {
          super.onReceive(context, intent)
        }
      } finally {
        pendingResult.finish()
      }
    }
  }

  override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
    super.onUpdate(context, appWidgetManager, appWidgetIds)
    // `map` rather than `all`: every widget must be updated, even after a failure.
    val succeeded = appWidgetIds.map { updateWidget(context, appWidgetManager, it) }.all { it }
    if (succeeded) cancelRetry(context) else scheduleRetry(context)
  }

  override fun onDisabled(context: Context) {
    super.onDisabled(context)
    cancelRetry(context)
  }

  // The regular update comes every 6 hours (updatePeriodMillis), so a failed update is retried
  // sooner, like the iOS widget. The alarm is inexact, so it needs no exact alarm permission and
  // the system can batch it; scheduling again replaces the pending one.
  private fun scheduleRetry(context: Context) {
    val alarmManager = context.getSystemService(AlarmManager::class.java)
    alarmManager.set(
      AlarmManager.ELAPSED_REALTIME,
      SystemClock.elapsedRealtime() + RETRY_DELAY_MILLIS,
      retryPendingIntent(context)
    )
  }

  private fun cancelRetry(context: Context) {
    context.getSystemService(AlarmManager::class.java).cancel(retryPendingIntent(context))
  }

  private fun retryPendingIntent(context: Context): PendingIntent {
    val intent = Intent(context, DailyPuzzleWidgetProvider::class.java).setAction(ACTION_RETRY)
    return PendingIntent.getBroadcast(
      context,
      0,
      intent,
      PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )
  }

  private fun buildClickPendingIntent(
    context: Context,
    appWidgetId: Int,
    puzzleId: String?
  ): PendingIntent {
    val intent = if (puzzleId != null) {
      Intent(Intent.ACTION_VIEW, Uri.parse("org.lishogi.mobile://training/daily/$puzzleId")).apply {
        setClass(context, MainActivity::class.java)
        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
      }
    } else {
      Intent(context, MainActivity::class.java).apply {
        action = Intent.ACTION_MAIN
        addCategory(Intent.CATEGORY_LAUNCHER)
        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
      }
    }
    return PendingIntent.getActivity(
      context,
      appWidgetId,
      intent,
      PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )
  }

  // Returns whether the puzzle was loaded and drawn.
  private fun updateWidget(
    context : Context,
    appWidgetManager : AppWidgetManager,
    appWidgetId : Int
  ): Boolean {
    var succeeded = false
    val remoteViews = RemoteViews(context.packageName, R.layout.widget_daily_puzzle)

    val dateStr = DateUtils.formatDateTime(
      context,
      System.currentTimeMillis(),
      DateUtils.FORMAT_SHOW_DATE or DateUtils.FORMAT_ABBREV_ALL
    )
    remoteViews.setTextViewText(R.id.daily_puzzle_date, dateStr)

    var puzzleId: String? = null
    try {
      val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
      val host = prefs.getString("lichessHost", null) ?: "lishogi.org"
      val puzzle = fetchDailyPuzzleWithRetry(host)

      puzzleId = puzzle.id
      remoteViews.setViewVisibility(R.id.no_puzzle, View.GONE)
      remoteViews.setViewVisibility(R.id.puzzle_board_image, View.VISIBLE)

      val (width, height) =
        diagramSize(context, appWidgetManager.getAppWidgetOptions(appWidgetId))
      val diagram = ShogiDiagram(context.assets)
        .draw(puzzle.position, width, height, context.getColor(R.color.widget_text_primary))
      remoteViews.setImageViewBitmap(R.id.puzzle_board_image, diagram)
      succeeded = true
    } catch (e: Exception) {
      // Log the exception itself: Log drops the stack trace of an UnknownHostException.
      Log.e("DailyPuzzleWidget", "Error updating widget $appWidgetId: $e", e)
      remoteViews.setViewVisibility(R.id.no_puzzle, View.VISIBLE)
      remoteViews.setViewVisibility(R.id.puzzle_board_image, View.GONE)
    }

    val clickPendingIntent = buildClickPendingIntent(context, appWidgetId, puzzleId)
    remoteViews.setOnClickPendingIntent(R.id.widget_container, clickPendingIntent)

    appWidgetManager.updateAppWidget(appWidgetId, remoteViews)
    return succeeded
  }

  // The width and height left for the diagram, in pixels, once the layout's padding, header and
  // margin are taken out.
  private fun diagramSize(context: Context, options: Bundle): Pair<Float, Float> {
    val metrics = context.resources.displayMetrics
    val isPortrait =
      context.resources.configuration.orientation == Configuration.ORIENTATION_PORTRAIT
    // In portrait the widget is minWidth x maxHeight, in landscape maxWidth x minHeight. The
    // options can be 0 before the launcher has filled them in: fall back to the provider's
    // declared size (widget_daily_puzzle_info.xml).
    val widthDp = options.getInt(
      if (isPortrait) AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH
      else AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH
    ).takeIf { it > 0 } ?: 300
    val heightDp = options.getInt(
      if (isPortrait) AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT
      else AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT
    ).takeIf { it > 0 } ?: 330

    // Keep in sync with widget_daily_puzzle.xml: 14dp horizontal and 10dp vertical padding,
    // a header as tall as its 14sp title (16dp icon at least) and a 6dp margin above the diagram.
    val titlePx = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, 14f, metrics) * 1.3f
    val headerPx = maxOf(16 * metrics.density, titlePx)
    val availableWidthPx = (widthDp - 2 * 14) * metrics.density
    val availableHeightPx = (heightDp - 2 * 10 - 6) * metrics.density - headerPx

    return Pair(availableWidthPx, availableHeightPx)
  }
}
