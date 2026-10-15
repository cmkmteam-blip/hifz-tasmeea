package org.hifztasmeea.app

import com.google.android.play.core.assetpacks.AssetPackManagerFactory
import com.google.android.play.core.assetpacks.AssetPackState
import com.google.android.play.core.assetpacks.AssetPackStateUpdateListener
import com.google.android.play.core.assetpacks.model.AssetPackStatus
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Backups are saved through the system file picker (file_picker), so the
// upstream "backupDB" method channel is no longer needed.
//
// Asset packs (PLAN 11.3): the Dart side asks for the folder of an on-demand
// pack ("location") or downloads it through Google Play ("fetch"). Builds that
// do not come from Google Play have no packs, so "location" returns null.
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            val pack = call.arguments as? String
            if (pack == null) {
                result.error("args", "Expected a pack name.", null)
                return@setMethodCallHandler
            }
            when (call.method) {
                "location" -> result.success(location(pack))
                "fetch" -> fetch(pack, result)
                else -> result.notImplemented()
            }
        }
    }

    private fun location(pack: String): String? {
        val manager = AssetPackManagerFactory.getInstance(this)
        return manager.getPackLocation(pack)?.assetsPath()
    }

    private fun fetch(pack: String, result: MethodChannel.Result) {
        val manager = AssetPackManagerFactory.getInstance(this)
        var answered = false
        val listener = object : AssetPackStateUpdateListener {
            override fun onStateUpdate(state: AssetPackState) {
                if (answered || state.name() != pack) return
                when (state.status()) {
                    AssetPackStatus.COMPLETED -> {
                        answered = true
                        manager.unregisterListener(this)
                        val path = location(pack)
                        if (path != null) result.success(path)
                        else result.error("pack", "Pack $pack has no folder.", null)
                    }
                    AssetPackStatus.FAILED, AssetPackStatus.CANCELED -> {
                        answered = true
                        manager.unregisterListener(this)
                        result.error("pack", "Download of $pack failed (code ${state.errorCode()}).", null)
                    }
                    AssetPackStatus.REQUIRES_USER_CONFIRMATION -> {
                        // Mobile data: Play asks the student first (its own dialog).
                        manager.showCellularDataConfirmation(this@MainActivity)
                    }
                }
            }
        }
        manager.registerListener(listener)
        manager.fetch(listOf(pack))
    }

    companion object {
        private const val CHANNEL = "org.hifztasmeea.app/asset_packs"
    }
}
