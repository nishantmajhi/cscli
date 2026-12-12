/* Course: CSC484 Mobile Application Development
 * Lab: Theme and Style - styles (reusable groups of view attributes, with inheritance)
 * and themes (styles applied to a whole activity/app) from xml/android_theme_style_styles.xml.
 * setTheme() must be called before setContentView(); the button switches between the
 * light and dark custom themes by re-creating the activity.
 * Android Studio: copy the styles file to res/values/android_theme_style_styles.xml and the
 * layout to res/layout/; needs AppCompat and com.google.android.material (the themes extend
 * Theme.MaterialComponents); minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import androidx.appcompat.app.AppCompatActivity;

public class android_theme_style extends AppCompatActivity {
    private static boolean dark = false;              // kept across recreate() in this simple demo

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        setTheme(dark ? R.style.Theme_Csit_Dark : R.style.Theme_Csit_Light);   // before inflating views
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_theme_style_layout);
        findViewById(R.id.btn_switch_theme).setOnClickListener(v -> {
            dark = !dark;
            recreate();                                // destroy and re-create with the new theme
        });
    }
}
