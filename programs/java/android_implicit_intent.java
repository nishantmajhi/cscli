/* Course: CSC484 Mobile Application Development
 * Lab: Working with intents - implicit intents: the system picks an app that can handle
 * the action. Opens a web page (ACTION_VIEW), the dialer (ACTION_DIAL, no permission needed),
 * a map location (geo: URI), an email draft (ACTION_SENDTO mailto:), and a share sheet
 * (ACTION_SEND with Intent.createChooser).
 * Android Studio: copy the layout xml/android_implicit_intent_layout.xml to res/layout/.
 * On Android 11+ resolveActivity() needs <queries> in the manifest (see xml/android_manifest.xml).
 */
package com.example.csit;

import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.widget.EditText;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;

public class android_implicit_intent extends AppCompatActivity {
    private void start(Intent intent) {
        try {
            startActivity(intent);
        } catch (ActivityNotFoundException e) {                     // no app can handle it
            Toast.makeText(this, "No app found for " + intent.getAction(), Toast.LENGTH_SHORT).show();
        }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_implicit_intent_layout);
        EditText input = findViewById(R.id.et_implicit_input);

        findViewById(R.id.btn_web).setOnClickListener(v ->
                start(new Intent(Intent.ACTION_VIEW, Uri.parse("https://tu.edu.np"))));
        findViewById(R.id.btn_dial).setOnClickListener(v ->
                start(new Intent(Intent.ACTION_DIAL, Uri.parse("tel:" + input.getText()))));
        findViewById(R.id.btn_map).setOnClickListener(v ->
                start(new Intent(Intent.ACTION_VIEW, Uri.parse("geo:27.6815,85.2866?q=Tribhuvan+University"))));
        findViewById(R.id.btn_email).setOnClickListener(v -> {
            Intent email = new Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:"));   // only email apps
            email.putExtra(Intent.EXTRA_EMAIL, new String[] {"teacher@example.com"});
            email.putExtra(Intent.EXTRA_SUBJECT, "CSC484 assignment");
            email.putExtra(Intent.EXTRA_TEXT, input.getText().toString());
            start(email);
        });
        findViewById(R.id.btn_share).setOnClickListener(v -> {
            Intent share = new Intent(Intent.ACTION_SEND);
            share.setType("text/plain");
            share.putExtra(Intent.EXTRA_TEXT, input.getText().toString());
            start(Intent.createChooser(share, "Share via"));          // always shows the chooser
        });
    }
}
