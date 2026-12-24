package com.cyl.search.flutter_cylsearch

import android.graphics.Color
import android.view.ContextThemeWrapper
import com.cyl.search.CYLSearchBarView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.nio.ByteBuffer
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

/**
 * A light/dark switch of the Flutter app reaches a platform view that is already on screen.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLFlutterSearchBarThemeTest {

    private class Messenger : BinaryMessenger {
        var handler: BinaryMessenger.BinaryMessageHandler? = null

        override fun send(channel: String, message: ByteBuffer?) = Unit

        override fun send(channel: String, message: ByteBuffer?, callback: BinaryMessenger.BinaryReply?) = Unit

        override fun setMessageHandler(channel: String, handler: BinaryMessenger.BinaryMessageHandler?) {
            this.handler = handler
        }
    }

    @Test
    fun anUpdateWithAnotherBrightnessRecolorsTheBarAndKeepsTheAppsColors() {
        val messenger = Messenger()
        val context = ContextThemeWrapper(
            RuntimeEnvironment.getApplication(),
            androidx.appcompat.R.style.Theme_AppCompat_Light_NoActionBar,
        )
        val arguments = mapOf<String, Any?>(
            "bottomSearchBarStyle" to true,
            "embedsInNavigationBar" to false,
            "brightness" to "light",
        )
        val bar = CYLFlutterSearchBarView(context, arguments, MethodChannel(messenger, "test")).getView() as CYLSearchBarView
        val lightFill = bar.fieldBackgroundColor
        val lightText = bar.textField.currentTextColor

        fun update(values: Map<String, Any?>) {
            val message = StandardMethodCodec.INSTANCE.encodeMethodCall(MethodCall("update", values))
            message.rewind()
            messenger.handler!!.onMessage(message) {}
        }

        val dark = arguments + mapOf("brightness" to "dark", "textColor" to Color.RED)
        update(dark)

        assertNotEquals(lightFill, bar.fieldBackgroundColor)
        assertEquals(Color.rgb(38, 38, 38), bar.fieldBackgroundColor)
        assertEquals(Color.RED, bar.textField.currentTextColor)

        // And back, with no color of the app's own to hide what the theme gives.
        bar.textColor = null
        update(arguments)
        assertEquals(lightFill, bar.fieldBackgroundColor)
        assertEquals(lightText, bar.textField.currentTextColor)
    }
}
