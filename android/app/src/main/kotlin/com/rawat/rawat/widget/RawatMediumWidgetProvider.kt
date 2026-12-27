package com.rawat.rawat.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import java.util.concurrent.Executors

class RawatMediumWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        RawatWidgetStore.updateMediumWidgets(context, appWidgetManager, appWidgetIds)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == RawatWidgetStore.ACTION_COMPLETE_TASK) {
            val itemId = intent.getStringExtra(RawatWidgetStore.EXTRA_ITEM_ID)?.trim().orEmpty()
            if (itemId.isNotEmpty()) {
                val pendingResult = goAsync()
                val appContext = context.applicationContext
                workerExecutor.execute {
                    try {
                        RawatWidgetStore.recordWidgetCompletion(appContext, itemId)
                    } finally {
                        pendingResult.finish()
                    }
                }
            }
        }
    }

    companion object {
        private val workerExecutor = Executors.newSingleThreadExecutor()
    }
}
