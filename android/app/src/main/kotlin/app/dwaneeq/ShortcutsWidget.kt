package app.dwaneeq

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray

/** The first shortcuts on the home screen. A tap opens the app, which saves. */
class ShortcutsWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = views(context)
        for (id in ids) manager.updateAppWidget(id, views)
    }

    companion object {
        const val TAPPED = "app.dwaneeq.TAPPED"
        private const val NEW_ENTRY = "new"
        private val buttons =
            listOf(R.id.shortcut1, R.id.shortcut2, R.id.shortcut3, R.id.shortcut4)

        private fun store(context: Context) =
            context.getSharedPreferences("shortcuts_widget", Context.MODE_PRIVATE)

        fun save(context: Context, ids: List<String>, labels: List<String>) {
            store(context).edit()
                .putString("ids", JSONArray(ids).toString())
                .putString("labels", JSONArray(labels).toString())
                .apply()
            AppWidgetManager.getInstance(context).updateAppWidget(
                ComponentName(context, ShortcutsWidget::class.java),
                views(context),
            )
        }

        private fun views(context: Context): RemoteViews {
            val ids = JSONArray(store(context).getString("ids", "[]"))
            val labels = JSONArray(store(context).getString("labels", "[]"))
            return RemoteViews(context.packageName, R.layout.shortcuts_widget).apply {
                setOnClickPendingIntent(R.id.add, open(context, NEW_ENTRY))
                for ((index, button) in buttons.withIndex()) {
                    val isUsed = index < ids.length() && index < labels.length()
                    setViewVisibility(button, if (isUsed) View.VISIBLE else View.GONE)
                    if (!isUsed) continue
                    setTextViewText(button, labels.getString(index))
                    setOnClickPendingIntent(button, open(context, ids.getString(index)))
                }
            }
        }

        private fun open(context: Context, tapped: String): PendingIntent {
            val intent = Intent(context, MainActivity::class.java)
                // Android keeps one intent for each address.
                .setData(Uri.parse("dwaneeq://widget/$tapped"))
                .setFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra(TAPPED, tapped)
            return PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }
}
