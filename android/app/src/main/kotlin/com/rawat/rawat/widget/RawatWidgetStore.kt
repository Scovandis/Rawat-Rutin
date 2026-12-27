package com.rawat.rawat.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import com.rawat.rawat.MainActivity
import com.rawat.rawat.R
import org.json.JSONArray
import org.json.JSONObject

data class WidgetTaskSnapshot(
    val id: String,
    val name: String,
    val statusLabel: String,
    val isCritical: Boolean,
)

data class WidgetBoardSnapshot(
    val dueTodayCount: Int,
    val dueTodayLabel: String,
    val emptyTitle: String,
    val tasks: List<WidgetTaskSnapshot>,
)

object RawatWidgetStore {
    private const val PREFS_NAME = "rawat_home_widget"
    private const val KEY_SNAPSHOT_JSON = "snapshot_json"
    private const val KEY_PENDING_COMPLETIONS = "pending_completions"

    const val ACTION_COMPLETE_TASK = "com.rawat.rawat.action.WIDGET_COMPLETE_TASK"
    const val EXTRA_ITEM_ID = "extra_item_id"

    private val prefsLock = Any()

    fun saveSnapshotJson(context: Context, json: String) {
        synchronized(prefsLock) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putString(KEY_SNAPSHOT_JSON, json)
                .commit()
        }
        updateAllWidgets(context)
    }

    fun consumePendingCompletions(context: Context): List<String> {
        val raw = synchronized(prefsLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val stored = prefs.getString(KEY_PENDING_COMPLETIONS, null) ?: return emptyList()
            prefs.edit().remove(KEY_PENDING_COMPLETIONS).commit()
            stored
        }
        return parseStringArray(raw)
    }

    fun recordWidgetCompletion(context: Context, itemId: String) {
        if (itemId.isBlank()) return
        synchronized(prefsLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

            val pending = parseStringArray(prefs.getString(KEY_PENDING_COMPLETIONS, null)).toMutableList()
            if (!pending.contains(itemId)) {
                pending.add(itemId)
            }
            val pendingJson = JSONArray(pending).toString()

            val currentSnapshotRaw = prefs.getString(KEY_SNAPSHOT_JSON, null)
            val updatedSnapshotRaw = if (currentSnapshotRaw != null) {
                removeTaskFromSnapshotJson(currentSnapshotRaw, itemId)
            } else {
                null
            }

            val editor = prefs.edit().putString(KEY_PENDING_COMPLETIONS, pendingJson)
            if (updatedSnapshotRaw != null) {
                editor.putString(KEY_SNAPSHOT_JSON, updatedSnapshotRaw)
            }
            editor.commit()
        }
        updateAllWidgets(context)
    }

    fun loadSnapshot(context: Context): WidgetBoardSnapshot {
        val raw = synchronized(prefsLock) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .getString(KEY_SNAPSHOT_JSON, null)
        } ?: return WidgetBoardSnapshot(
            dueTodayCount = 0,
            dueTodayLabel = context.getString(R.string.widget_due_today_default),
            emptyTitle = context.getString(R.string.widget_empty_default),
            tasks = emptyList(),
        )
        return parseSnapshotJson(
            raw = raw,
            fallbackDueTodayLabel = context.getString(R.string.widget_due_today_default),
            fallbackEmptyTitle = context.getString(R.string.widget_empty_default),
        )
    }

    internal fun parseSnapshotJson(
        raw: String,
        fallbackDueTodayLabel: String,
        fallbackEmptyTitle: String,
    ): WidgetBoardSnapshot {
        return try {
            val obj = JSONObject(raw)
            val arr = obj.optJSONArray("tasks") ?: JSONArray()
            val tasks = buildList {
                for (i in 0 until arr.length()) {
                    val item = arr.optJSONObject(i) ?: continue
                    val id = item.optString("id")
                    val name = item.optString("name")
                    if (id.isNotBlank() && name.isNotBlank()) {
                        add(
                            WidgetTaskSnapshot(
                                id = id,
                                name = name,
                                statusLabel = item.optString("statusLabel"),
                                isCritical = item.optBoolean("isCritical", false),
                            ),
                        )
                    }
                }
            }
            WidgetBoardSnapshot(
                dueTodayCount = obj.optInt("dueTodayCount", 0).coerceAtLeast(0),
                dueTodayLabel = obj.optString("dueTodayLabel", fallbackDueTodayLabel)
                    .ifBlank { fallbackDueTodayLabel },
                emptyTitle = obj.optString("emptyTitle", fallbackEmptyTitle)
                    .ifBlank { fallbackEmptyTitle },
                tasks = tasks,
            )
        } catch (_: Exception) {
            WidgetBoardSnapshot(
                dueTodayCount = 0,
                dueTodayLabel = fallbackDueTodayLabel,
                emptyTitle = fallbackEmptyTitle,
                tasks = emptyList(),
            )
        }
    }

    fun updateAllWidgets(context: Context) {
        val manager = AppWidgetManager.getInstance(context) ?: return
        val smallIds = manager.getAppWidgetIds(
            ComponentName(context, RawatSmallWidgetProvider::class.java),
        )
        if (smallIds.isNotEmpty()) {
            updateSmallWidgets(context, manager, smallIds)
        }
        val mediumIds = manager.getAppWidgetIds(
            ComponentName(context, RawatMediumWidgetProvider::class.java),
        )
        if (mediumIds.isNotEmpty()) {
            updateMediumWidgets(context, manager, mediumIds)
        }
    }

    fun updateSmallWidgets(
        context: Context,
        manager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val snapshot = loadSnapshot(context)
        val launchIntent = launchAppPendingIntent(context, requestCode = 7001)
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_rawat_small)
            views.setTextViewText(R.id.widget_small_count, snapshot.dueTodayCount.toString())
            views.setTextViewText(R.id.widget_small_label, snapshot.dueTodayLabel)
            val firstTask = snapshot.tasks.firstOrNull()
            if (firstTask != null) {
                views.setTextViewText(R.id.widget_small_task_name, firstTask.name)
                views.setTextViewText(R.id.widget_small_task_status, firstTask.statusLabel)
                views.setViewVisibility(R.id.widget_small_task_status, View.VISIBLE)
            } else {
                views.setTextViewText(R.id.widget_small_task_name, snapshot.emptyTitle)
                views.setViewVisibility(R.id.widget_small_task_status, View.GONE)
            }
            views.setOnClickPendingIntent(R.id.widget_small_root, launchIntent)
            manager.updateAppWidget(appWidgetId, views)
        }
    }

    fun updateMediumWidgets(
        context: Context,
        manager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val snapshot = loadSnapshot(context)
        val launchIntent = launchAppPendingIntent(context, requestCode = 7002)

        val rowIds = intArrayOf(R.id.widget_row_0, R.id.widget_row_1, R.id.widget_row_2, R.id.widget_row_3)
        val nameIds = intArrayOf(R.id.widget_name_0, R.id.widget_name_1, R.id.widget_name_2, R.id.widget_name_3)
        val statusIds = intArrayOf(R.id.widget_status_0, R.id.widget_status_1, R.id.widget_status_2, R.id.widget_status_3)
        val checkIds = intArrayOf(R.id.widget_check_0, R.id.widget_check_1, R.id.widget_check_2, R.id.widget_check_3)

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_rawat_medium)
            views.setTextViewText(R.id.widget_med_badge, "${snapshot.dueTodayCount} ${snapshot.dueTodayLabel}")
            views.setOnClickPendingIntent(R.id.widget_med_header, launchIntent)

            if (snapshot.tasks.isEmpty()) {
                views.setTextViewText(R.id.widget_med_empty, snapshot.emptyTitle)
                views.setViewVisibility(R.id.widget_med_empty, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.widget_med_empty, View.GONE)
            }

            for (i in 0 until 4) {
                val task = snapshot.tasks.getOrNull(i)
                if (task == null) {
                    views.setViewVisibility(rowIds[i], View.GONE)
                } else {
                    views.setViewVisibility(rowIds[i], View.VISIBLE)
                    views.setTextViewText(nameIds[i], task.name)
                    views.setTextViewText(statusIds[i], task.statusLabel)
                    views.setOnClickPendingIntent(rowIds[i], launchIntent)

                    val completeIntent = Intent(context, RawatMediumWidgetProvider::class.java).apply {
                        action = ACTION_COMPLETE_TASK
                        putExtra(EXTRA_ITEM_ID, task.id)
                    }
                    val completePendingIntent = PendingIntent.getBroadcast(
                        context,
                        7100 + i,
                        completeIntent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    )
                    views.setOnClickPendingIntent(checkIds[i], completePendingIntent)
                }
            }
            manager.updateAppWidget(appWidgetId, views)
        }
    }

    private fun launchAppPendingIntent(context: Context, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    internal fun parseStringArray(raw: String?): List<String> {
        if (raw.isNullOrBlank()) return emptyList()
        return try {
            val arr = JSONArray(raw)
            buildList {
                for (i in 0 until arr.length()) {
                    val v = arr.optString(i)
                    if (v.isNotBlank()) add(v)
                }
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    internal fun removeTaskFromSnapshotJson(raw: String, itemId: String): String? {
        return try {
            val obj = JSONObject(raw)
            val arr = obj.optJSONArray("tasks") ?: return raw
            val nextArr = JSONArray()
            var removed = false
            for (i in 0 until arr.length()) {
                val item = arr.optJSONObject(i) ?: continue
                if (item.optString("id") == itemId) {
                    removed = true
                } else {
                    nextArr.put(item)
                }
            }
            if (removed) {
                val count = obj.optInt("dueTodayCount", 0)
                if (count > 0) {
                    obj.put("dueTodayCount", count - 1)
                }
                obj.put("tasks", nextArr)
            }
            obj.toString()
        } catch (_: Exception) {
            null
        }
    }
}
