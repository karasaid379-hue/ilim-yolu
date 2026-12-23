package org.ilimyolu.ilim_yolu

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioManager
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * "Kulaklık çıkarıldı" (ACTION_AUDIO_BECOMING_NOISY) olayını Dart'a taşır.
 *
 * audio_session 0.2.4 bu olayı yalnız ses odağı alındıysa iletir; uygulama
 * Android'de ses odağı istemediği için (müzikle karışma kararı, ADR 0018) kendi
 * alıcısını kullanır. İzin gerekmez, ses odağı istenmez, ağ yoktur, veri
 * cihazdan çıkmaz. Protokol: Dart `ilim_audio` paketindeki
 * `android_noisy_channel.dart` ile aynıdır.
 */
class AudioRouteChannel(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private var receiver: BroadcastReceiver? = null

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            WATCH -> {
                register()
                result.success(null)
            }
            UNWATCH -> {
                unregister()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun register() {
        if (receiver != null) return
        val noisyReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action == AudioManager.ACTION_AUDIO_BECOMING_NOISY) {
                    channel.invokeMethod(BECOMING_NOISY, null)
                }
            }
        }
        val filter = IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(noisyReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context.registerReceiver(noisyReceiver, filter)
        }
        receiver = noisyReceiver
    }

    private fun unregister() {
        val current = receiver ?: return
        receiver = null
        try {
            context.unregisterReceiver(current)
        } catch (_: IllegalArgumentException) {
            // Alıcı zaten kaldırılmış.
        }
    }

    /** Motor kapanırken alıcıyı ve kanalı bırakır. */
    fun dispose() {
        unregister()
        channel.setMethodCallHandler(null)
    }

    private companion object {
        const val CHANNEL_NAME = "ilim/audio_route"
        const val WATCH = "watchBecomingNoisy"
        const val UNWATCH = "unwatchBecomingNoisy"
        const val BECOMING_NOISY = "becomingNoisy"
    }
}
