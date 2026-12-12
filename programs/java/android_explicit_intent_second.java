/* Course: CSC484 Mobile Application Development
 * Lab: Working with intents - the second activity of the explicit-intent example
 * Reads the extras sent by android_explicit_intent, shows a grade, and sends a reply
 * back with setResult(RESULT_OK, data) before finish().
 * Android Studio: copy with xml/android_explicit_intent_second_layout.xml (res/layout/) and
 * declare it in AndroidManifest.xml. Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.content.Intent;
import android.os.Bundle;
import android.widget.EditText;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;

public class android_explicit_intent_second extends AppCompatActivity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_explicit_intent_second_layout);

        Intent intent = getIntent();                                    // the intent that started us
        String name = intent.getStringExtra(android_explicit_intent.EXTRA_NAME);
        int marks = intent.getIntExtra(android_explicit_intent.EXTRA_MARKS, 0);
        String grade = marks >= 80 ? "Distinction" : marks >= 60 ? "First division" : marks >= 40 ? "Pass" : "Fail";
        ((TextView) findViewById(R.id.tv_second_info)).setText(name + " scored " + marks + ": " + grade);

        EditText message = findViewById(R.id.et_second_reply);
        findViewById(R.id.btn_second_reply).setOnClickListener(v -> {
            Intent data = new Intent();
            data.putExtra(android_explicit_intent.EXTRA_REPLY, message.getText().toString());
            setResult(RESULT_OK, data);
            finish();                                                    // back to the first activity
        });
    }
}
