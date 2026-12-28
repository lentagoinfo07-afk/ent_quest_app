package kz.qadam.ent_quest_app

import android.app.*
import android.app.job.JobParameters
import android.app.job.JobService
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import org.json.JSONArray
import java.net.URL
import javax.net.ssl.HttpsURLConnection
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

// Reads only the public feed. No session token or personal progress leaves the app.
class NewsJob : JobService() {
    private var running: JobParameters? = null
    override fun onStopJob(params:JobParameters):Boolean {
        running=null
        return false
    }
    override fun onStartJob(params:JobParameters):Boolean {
        running=params
        val prefs=getSharedPreferences("publicNews", MODE_PRIVATE)
        val manager=getSystemService(NotificationManager::class.java)
        val url=prefs.getString("url",null) ?: return false
        val key=prefs.getString("key",null) ?: return false
        if (!manager.areNotificationsEnabled()) return false
        val cursor=prefs.getLong("cursor",0)
        val since=SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'",Locale.US).apply {
            timeZone=TimeZone.getTimeZone("UTC")
        }.format(java.util.Date(prefs.getLong("since",0)))
        Thread {
            val rows=runCatching {
                val endpoint="$url/rest/v1/qadam_notifications?select=id,kind,kk,ru,en&id=gt.$cursor&created_at=gte.$since&order=id.desc&limit=50"
                val conn=URL(endpoint).openConnection() as HttpsURLConnection
                try {
                    conn.connectTimeout=8000
                    conn.readTimeout=8000
                    conn.instanceFollowRedirects=false
                    conn.setRequestProperty("apikey",key)
                    JSONArray(conn.inputStream.bufferedReader().use { it.readText() })
                } finally { conn.disconnect() }
            }.getOrNull()
            Handler(Looper.getMainLooper()).post {
                if (running !== params) return@post
                try {
                    if (rows!=null && rows.length()>0 && manager.areNotificationsEnabled()) {
                        val lang=prefs.getString("lang","kk") ?: "kk"
                        val fresh=(0 until rows.length()).map { rows.getJSONObject(it) }
                            .filter { !it.isNull(lang) && it.getLong("id")>prefs.getLong("cursor",0) }
                        if (fresh.isNotEmpty()) {
                            val first=fresh.first()
                            val labels=when (first.getString("kind")) {
                                "lesson" -> listOf("Жаңа сабақ","Новый урок","New lesson")
                                "motivation" -> listOf("Бүгінгі сөз","Слово дня","Thought of the day")
                                else -> listOf("Әкімшілік","Администрация","Announcement")
                            }
                            val title=labels[when(lang){"ru"->1;"en"->2;else->0}]
                            val intent=Intent(this,MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
                            val tap=PendingIntent.getActivity(this,845,intent,PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
                            @Suppress("DEPRECATION")
                            val builder=if (Build.VERSION.SDK_INT>=26) {
                                manager.createNotificationChannel(NotificationChannel("news","Qadam",NotificationManager.IMPORTANCE_DEFAULT))
                                Notification.Builder(this,"news")
                            } else Notification.Builder(this)
                            manager.notify(845,builder.setSmallIcon(R.drawable.ic_news)
                                .setContentTitle(title).setContentText(first.getString(lang))
                                .setStyle(Notification.InboxStyle().apply { fresh.take(5).forEach { addLine(it.getString(lang)) } })
                                .setContentIntent(tap).setNumber(fresh.size).setAutoCancel(true).build())
                        }
                        prefs.edit().putLong("cursor",maxOf(prefs.getLong("cursor",0),rows.getJSONObject(0).getLong("id"))).apply()
                    }
                } catch (_: SecurityException) {
                    // Permission was revoked while the request was running.
                } finally {
                    running=null
                    jobFinished(params,false)
                }
            }
        }.start()
        return true
    }
}
