/* Course: CSC484 Mobile Application Development
 * Unit 6: Wireless connectivity and mobile applications - SMS
 * Two ways to send an SMS: (1) an implicit ACTION_SENDTO "smsto:" intent that opens the
 * messaging app (no permission needed), and (2) SmsManager.sendTextMessage() directly, which
 * needs the SEND_SMS runtime permission (long messages are split with divideMessage()).
 * Needs <uses-permission android:name="android.permission.SEND_SMS"/> for (2) and a SIM;
 * layout: xml/android_send_sms_layout.xml -> res/layout/. AppCompat; minSdk 24.
 */
package com.example.csit;

import android.Manifest;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.telephony.SmsManager;
import android.widget.EditText;
import android.widget.Toast;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;
import java.util.ArrayList;

public class android_send_sms extends AppCompatActivity {
    private EditText number, message;

    private final ActivityResultLauncher<String> permission = registerForActivityResult(
            new ActivityResultContracts.RequestPermission(), granted -> {
                if (granted) sendDirect();
                else Toast.makeText(this, "SEND_SMS permission denied", Toast.LENGTH_SHORT).show();
            });

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_send_sms_layout);
        number = findViewById(R.id.et_sms_number);
        message = findViewById(R.id.et_sms_message);

        findViewById(R.id.btn_sms_app).setOnClickListener(v -> {
            Intent intent = new Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:" + number.getText()));
            intent.putExtra("sms_body", message.getText().toString());
            startActivity(intent);                                    // user reviews and presses Send
        });
        findViewById(R.id.btn_sms_direct).setOnClickListener(v -> {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.SEND_SMS) == PackageManager.PERMISSION_GRANTED) {
                sendDirect();
            } else {
                permission.launch(Manifest.permission.SEND_SMS);
            }
        });
    }

    @SuppressWarnings("deprecation")                                  // SmsManager.getDefault() before API 31
    private void sendDirect() {
        String to = number.getText().toString().trim();
        if (to.isEmpty()) {
            number.setError("Enter a number");
            return;
        }
        SmsManager sms = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
                ? getSystemService(SmsManager.class) : SmsManager.getDefault();
        ArrayList<String> parts = sms.divideMessage(message.getText().toString());   // 160-character parts
        sms.sendMultipartTextMessage(to, null, parts, null, null);
        Toast.makeText(this, "Sent in " + parts.size() + " part(s)", Toast.LENGTH_SHORT).show();
    }
}
