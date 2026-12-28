package kz.qadam.ent_quest_app

import android.Manifest
import android.app.NotificationManager
import android.app.job.JobInfo
import android.app.job.JobScheduler
import android.content.ComponentName
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private val scheduler get() = getSystemService(JobScheduler::class.java)
    private val manager get() = getSystemService(NotificationManager::class.java)
    private val prefs get() = getSharedPreferences("publicNews", MODE_PRIVATE)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qadam/notifications")
            .setMethodCallHandler { call, result ->
                val cursor = call.argument<Number>("cursor")?.toLong() ?: 0L
                prefs.edit().putString("lang",call.argument<String>("lang"))
                    .putString("url",call.argument<String>("url"))
                    .putString("key",call.argument<String>("key")).apply()
                when (call.method) {
                    "enable" -> {
                        if (pending != null) {
                            result.error("busy",null,null)
                            return@setMethodCallHandler
                        }
                        prefs.edit().putLong("cursor",cursor)
                            .putLong("since",System.currentTimeMillis()).apply()
                        if (Build.VERSION.SDK_INT >= 33 && !manager.areNotificationsEnabled()) {
                            pending = result
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS),845)
                        } else enable(result)
                    }
                    "disable" -> {
                        scheduler.cancel(845)
                        manager.cancel(845)
                        result.success(false)
                    }
                    "seen","status" -> {
                        if (call.method == "seen") {
                            prefs.edit().putLong("cursor",maxOf(cursor,prefs.getLong("cursor",0))).apply()
                            manager.cancel(845)
                        }
                        result.success(manager.areNotificationsEnabled() && scheduler.getPendingJob(845)!=null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun enable(result: MethodChannel.Result) {
        if (!manager.areNotificationsEnabled()) {
            result.error("disabled",null,null)
            return
        }
        val job = JobInfo.Builder(845,ComponentName(this, NewsJob::class.java))
            .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
            .setPeriodic(15*60*1000L).setPersisted(true).build()
        result.success(scheduler.schedule(job)==JobScheduler.RESULT_SUCCESS)
    }

    override fun onRequestPermissionsResult(requestCode:Int, permissions:Array<out String>, grantResults:IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode==845) {
            pending?.let { enable(it) }
            pending=null
        }
    }
}
