/* Course: CSC484 Mobile Application Development
 * Lab: Concept of Android layouts - RelativeLayout
 * A login screen whose views are positioned relative to the parent and to each other
 * (xml/android_relative_layout_layout.xml). Shows a Toast with the result of the check.
 * Android Studio: copy to app/src/main/java/com/example/csit/, the layout to
 * res/layout/android_relative_layout_layout.xml, and declare it in AndroidManifest.xml.
 * Needs AndroidX AppCompat; minSdk 24. Demo login: admin / admin123
 */
package com.example.csit;

import android.os.Bundle;
import android.widget.EditText;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;

public class android_relative_layout extends AppCompatActivity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_relative_layout_layout);
        EditText user = findViewById(R.id.et_username);
        EditText pass = findViewById(R.id.et_password);
        findViewById(R.id.btn_login).setOnClickListener(v -> {
            boolean ok = user.getText().toString().equals("admin")
                    && pass.getText().toString().equals("admin123");
            Toast.makeText(this, ok ? "Login successful" : "Invalid credentials", Toast.LENGTH_SHORT).show();
        });
        findViewById(R.id.tv_forgot).setOnClickListener(v ->
                Toast.makeText(this, "Contact the administrator", Toast.LENGTH_LONG).show());
    }
}
