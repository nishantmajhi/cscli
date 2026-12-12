/* Course: CSC484 Mobile Application Development
 * Lab: Advanced - FCM (Firebase Cloud Messaging); Unit 9: push (active transactions)
 * A FirebaseMessagingService: onNewToken() receives the device registration token (send it
 * to your server), onMessageReceived() handles data/notification messages while the app is
 * in the foreground and shows a system notification on a notification channel.
 * Setup: add the app in the Firebase console, put google-services.json in app/, apply the
 * com.google.gms.google-services plugin, add implementation 'com.google.firebase:firebase-messaging',
 * declare the service with the MESSAGING_EVENT intent filter (xml/android_manifest.xml) and, on
 * Android 13+, request POST_NOTIFICATIONS. Test: Firebase console > Messaging > send test message.
 */
package com.example.csit;

import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Intent;
import android.os.Build;
import android.util.Log;
import androidx.annotation.NonNull;
import androidx.core.app.NotificationCompat;
import androidx.core.app.NotificationManagerCompat;
import com.google.firebase.messaging.FirebaseMessagingService;
import com.google.firebase.messaging.RemoteMessage;
import java.util.Map;

public class android_fcm_service extends FirebaseMessagingService {
    private static final String TAG = "FCM";
    static final String CHANNEL_ID = "csit_news";

    @Override
    public void onNewToken(@NonNull String token) {
        // Called on first start and whenever the token changes; the server uses it to address this device
        Log.d(TAG, "New FCM token: " + token);
        // sendTokenToServer(token);
    }

    @Override
    public void onMessageReceived(@NonNull RemoteMessage message) {
        Log.d(TAG, "Message from " + message.getFrom());
        String title = "CSIT notice";
        String body = "";
        Map<String, String> data = message.getData();             // custom key/value payload
        if (!data.isEmpty()) {
            title = data.containsKey("title") ? data.get("title") : title;
            body = data.containsKey("body") ? data.get("body") : data.toString();
        }
        RemoteMessage.Notification n = message.getNotification(); // console "notification" messages
        if (n != null) {
            if (n.getTitle() != null) title = n.getTitle();
            if (n.getBody() != null) body = n.getBody();
        }
        showNotification(title, body);
    }

    private void showNotification(String title, String body) {
        NotificationManager manager = getSystemService(NotificationManager.class);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && manager != null) {   // channels: Android 8+
            manager.createNotificationChannel(new NotificationChannel(CHANNEL_ID, "CSIT news",
                    NotificationManager.IMPORTANCE_DEFAULT));
        }
        Intent open = new Intent(this, android_main_menu.class);              // tap opens the app
        open.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP);
        PendingIntent pending = PendingIntent.getActivity(this, 0, open, PendingIntent.FLAG_IMMUTABLE);

        NotificationCompat.Builder builder = new NotificationCompat.Builder(this, CHANNEL_ID)
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle(title)
                .setContentText(body)
                .setAutoCancel(true)
                .setContentIntent(pending);
        NotificationManagerCompat compat = NotificationManagerCompat.from(this);
        if (compat.areNotificationsEnabled()) {                  // false if POST_NOTIFICATIONS was denied
            try {
                compat.notify((int) System.currentTimeMillis(), builder.build());
            } catch (SecurityException e) {
                Log.w(TAG, "Notification permission missing", e);
            }
        }
    }
}
