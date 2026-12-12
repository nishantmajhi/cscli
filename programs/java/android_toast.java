/* Course: CSC484 Mobile Application Development
 * Lab: Toast - short and long Toast messages, a Toast with a custom layout
 * (xml/android_toast_custom.xml; custom toast views are deprecated from API 30 and only
 * shown while the app is in the foreground) and, for comparison, a Material Snackbar
 * with an action.
 * Android Studio: copy both layouts to res/layout/; needs AppCompat and com.google.android.material; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;
import com.google.android.material.snackbar.Snackbar;

public class android_toast extends AppCompatActivity {
    @Override
    @SuppressWarnings("deprecation")                         // Toast.setView, kept to show custom toasts
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_toast_layout);

        findViewById(R.id.btn_short).setOnClickListener(v ->
                Toast.makeText(this, "Saved (LENGTH_SHORT, about 2 s)", Toast.LENGTH_SHORT).show());
        findViewById(R.id.btn_long).setOnClickListener(v ->
                Toast.makeText(getApplicationContext(), "Uploading... (LENGTH_LONG, about 3.5 s)", Toast.LENGTH_LONG).show());

        findViewById(R.id.btn_custom).setOnClickListener(v -> {
            View layout = getLayoutInflater().inflate(R.layout.android_toast_custom, null);
            ((TextView) layout.findViewById(R.id.tv_toast_text)).setText("Custom toast with an icon");
            Toast toast = new Toast(getApplicationContext());
            toast.setDuration(Toast.LENGTH_LONG);
            toast.setGravity(Gravity.CENTER, 0, 0);
            toast.setView(layout);                          // deprecated in API 30 but still works in the foreground
            toast.show();
        });

        findViewById(R.id.btn_snackbar).setOnClickListener(v ->
                Snackbar.make(v, "Message deleted", Snackbar.LENGTH_LONG)
                        .setAction("UNDO", undo -> Toast.makeText(this, "Restored", Toast.LENGTH_SHORT).show())
                        .show());
    }
}
