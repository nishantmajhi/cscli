/* Course: CSC484 Mobile Application Development
 * Lab: Working with intents - an explicit intent that starts android_explicit_intent_second
 * and passes data with putExtra(); the second activity returns a result, received here
 * with the Activity Result API (registerForActivityResult replaces startActivityForResult).
 * Android Studio: copy both activities and both layouts (android_explicit_intent_layout.xml,
 * android_explicit_intent_second_layout.xml); declare both in AndroidManifest.xml. AppCompat; minSdk 24.
 */
package com.example.csit;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.widget.EditText;
import android.widget.TextView;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AppCompatActivity;

public class android_explicit_intent extends AppCompatActivity {
    static final String EXTRA_NAME = "com.example.csit.NAME";
    static final String EXTRA_MARKS = "com.example.csit.MARKS";
    static final String EXTRA_REPLY = "com.example.csit.REPLY";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_explicit_intent_layout);
        EditText name = findViewById(R.id.et_intent_name);
        EditText marks = findViewById(R.id.et_intent_marks);
        TextView reply = findViewById(R.id.tv_intent_reply);

        // Called when the second activity finishes
        ActivityResultLauncher<Intent> launcher = registerForActivityResult(
                new ActivityResultContracts.StartActivityForResult(), result -> {
                    if (result.getResultCode() == Activity.RESULT_OK && result.getData() != null) {
                        reply.setText("Reply: " + result.getData().getStringExtra(EXTRA_REPLY));
                    } else {
                        reply.setText("Second activity cancelled");
                    }
                });

        findViewById(R.id.btn_intent_open).setOnClickListener(v -> {
            int m;
            try {
                m = Integer.parseInt(marks.getText().toString());
            } catch (NumberFormatException e) {
                marks.setError("Enter marks");
                return;
            }
            // Explicit intent: names the exact class to start
            Intent intent = new Intent(this, android_explicit_intent_second.class);
            intent.putExtra(EXTRA_NAME, name.getText().toString());
            intent.putExtra(EXTRA_MARKS, m);
            launcher.launch(intent);
        });
    }
}
