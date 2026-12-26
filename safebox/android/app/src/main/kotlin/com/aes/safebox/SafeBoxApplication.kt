package com.aes.safebox

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager

/**
 * Application class для создания notification channels при старте процесса.
 * Это гарантирует, что каналы существуют даже при boot-старте FGS.
 */
class SafeBoxApplication : Application() {
  override fun onCreate() {
    super.onCreate()
    createNotificationChannels()
  }

  private fun createNotificationChannels() {

    val manager = getSystemService(NOTIFICATION_SERVICE) as NotificationManager

    // Канал для FGS (background receiver)
    val receiverChannel = NotificationChannel(
      "safebox_receiver",
      getString(R.string.receiverChannelName),
      NotificationManager.IMPORTANCE_LOW
    ).apply {
      description = getString(R.string.receiverText)
      setShowBadge(false)
      setSound(null, null)
      enableVibration(false)
    }
    manager.createNotificationChannel(receiverChannel)

    // Канал для autofill статусов
    val statusChannel = NotificationChannel(
      "safebox_autofill_status",
      getString(R.string.autofillChannelStatus),
      NotificationManager.IMPORTANCE_LOW
    )
    manager.createNotificationChannel(statusChannel)

    // Канал для autofill запросов
    val confirmChannel = NotificationChannel(
      "safebox_autofill_confirm",
      getString(R.string.autofillChannelConfirm),
      NotificationManager.IMPORTANCE_HIGH
    ).apply {
      description = getString(R.string.autofillChannelConfirmDescription)
    }
    manager.createNotificationChannel(confirmChannel)
  }
}
