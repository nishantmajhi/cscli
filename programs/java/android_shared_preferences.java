/* Course: CSC484 Mobile Application Development
 * Lab: Shared Preference - saving small key-value settings that survive app restarts
 * Saves a user name, a "remember me" flag, a dark-mode switch and a launch counter with
 * SharedPreferences.Editor.apply(), reads them back in onCreate(), and clears them.
 * Android Studio: copy to app/src/main/java/com/example/csit/ and the layout
 * xml/android_shared_preferences_layout.xml to res/layout/. Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.Bundle;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;
import androidx.appcompat.app.AppCompatDelegate;
import androidx.appcompat.widget.SwitchCompat;

public class android_shared_preferences extends AppCompatActivity {
    static final String PREFS = "settings";            // file data/data/<package>/shared_prefs/settings.xml
    static final String KEY_NAME = "user_name";
    static final String KEY_REMEMBER = "remember";
    static final String KEY_DARK = "dark_mode";
    static final String KEY_LAUNCHES = "launches";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_shared_preferences_layout);
        SharedPreferences prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE);

        EditText name = findViewById(R.id.et_pref_name);
        CheckBox remember = findViewById(R.id.cb_pref_remember);
        SwitchCompat dark = findViewById(R.id.sw_pref_dark);
        TextView info = findViewById(R.id.tv_pref_info);

        // Read (with default values when a key is missing)
        int launches = prefs.getInt(KEY_LAUNCHES, 0) + 1;
        prefs.edit().putInt(KEY_LAUNCHES, launches).apply();
        if (prefs.getBoolean(KEY_REMEMBER, false)) {
            name.setText(prefs.getString(KEY_NAME, ""));
            remember.setChecked(true);
        }
        dark.setChecked(prefs.getBoolean(KEY_DARK, false));
        info.setText("This screen has been opened " + launches + " time(s)");

        findViewById(R.id.btn_pref_save).setOnClickListener(v -> {
            SharedPreferences.Editor editor = prefs.edit();
            editor.putString(KEY_NAME, name.getText().toString());
            editor.putBoolean(KEY_REMEMBER, remember.isChecked());
            editor.putBoolean(KEY_DARK, dark.isChecked());
            editor.apply();                              // asynchronous write; commit() is synchronous
            Toast.makeText(this, "Saved", Toast.LENGTH_SHORT).show();
        });

        dark.setOnCheckedChangeListener((button, isChecked) -> AppCompatDelegate.setDefaultNightMode(
                isChecked ? AppCompatDelegate.MODE_NIGHT_YES : AppCompatDelegate.MODE_NIGHT_NO));

        findViewById(R.id.btn_pref_clear).setOnClickListener(v -> {
            prefs.edit().clear().apply();
            name.setText("");
            remember.setChecked(false);
            info.setText("All preferences cleared");
        });
    }
}
