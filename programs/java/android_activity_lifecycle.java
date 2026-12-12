/* Course: CSC484 Mobile Application Development
 * Lab: Introduction to Activity - simple activity information and the activity life cycle
 * Logs onCreate, onStart, onResume, onPause, onStop, onRestart and onDestroy (see Logcat,
 * tag "Lifecycle") and shows them on screen; saves a counter in onSaveInstanceState() so it
 * survives a rotation (the activity is destroyed and re-created).
 * Android Studio: copy the layout xml/android_activity_lifecycle_layout.xml to res/layout/.
 * Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.util.Log;
import android.widget.Button;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;

public class android_activity_lifecycle extends AppCompatActivity {
    private static final String TAG = "Lifecycle";
    private TextView log;
    private int taps = 0;

    private void record(String event) {
        Log.d(TAG, event);
        if (log != null) log.append(event + "\n");
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_activity_lifecycle_layout);
        log = findViewById(R.id.tv_lifecycle_log);
        if (savedInstanceState != null) {
            taps = savedInstanceState.getInt("taps");               // restored after rotation
        }
        Button tap = findViewById(R.id.btn_tap);
        tap.setText("Taps: " + taps);
        tap.setOnClickListener(v -> tap.setText("Taps: " + (++taps)));
        record("onCreate (saved state " + (savedInstanceState == null ? "none" : "restored") + ")");
        record("Activity: " + getLocalClassName() + ", task id " + getTaskId());
    }

    @Override protected void onStart()   { super.onStart();   record("onStart - visible"); }
    @Override protected void onResume()  { super.onResume();  record("onResume - in the foreground, interactive"); }
    @Override protected void onPause()   { super.onPause();   record("onPause - losing focus"); }
    @Override protected void onStop()    { super.onStop();    record("onStop - no longer visible"); }
    @Override protected void onRestart() { super.onRestart(); record("onRestart - coming back"); }
    @Override protected void onDestroy() { super.onDestroy(); record("onDestroy"); }

    @Override
    protected void onSaveInstanceState(@NonNull Bundle outState) {
        super.onSaveInstanceState(outState);
        outState.putInt("taps", taps);
        record("onSaveInstanceState (taps=" + taps + ")");
    }
}
