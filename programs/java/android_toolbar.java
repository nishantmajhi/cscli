/* Course: CSC484 Mobile Application Development
 * Lab: Concept of Android layouts - Toolbar (app bar) with title, subtitle, navigation
 * icon and action items from a menu resource (xml/android_toolbar_menu.xml).
 * The activity theme must have no action bar (Theme.AppCompat.Light.NoActionBar or
 * Theme.Material3.DayNight.NoActionBar), because setSupportActionBar installs our Toolbar.
 * Android Studio: layout -> res/layout/android_toolbar_layout.xml, menu -> res/menu/android_toolbar_menu.xml.
 * Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.view.Menu;
import android.view.MenuItem;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;
import androidx.appcompat.widget.Toolbar;

public class android_toolbar extends AppCompatActivity {
    private TextView status;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_toolbar_layout);
        Toolbar toolbar = findViewById(R.id.toolbar);
        setSupportActionBar(toolbar);                          // the Toolbar becomes the app bar
        if (getSupportActionBar() != null) {
            getSupportActionBar().setTitle("Notes");
            getSupportActionBar().setSubtitle("CSC484 lab");
            getSupportActionBar().setDisplayHomeAsUpEnabled(true);   // back arrow
        }
        status = findViewById(R.id.tv_status);
    }

    @Override
    public boolean onCreateOptionsMenu(Menu menu) {
        getMenuInflater().inflate(R.menu.android_toolbar_menu, menu);
        return true;
    }

    @Override
    public boolean onOptionsItemSelected(MenuItem item) {
        int id = item.getItemId();
        if (id == android.R.id.home) {                         // the navigation (back) icon
            finish();
            return true;
        } else if (id == R.id.action_search) {
            status.setText("Search tapped");
            return true;
        } else if (id == R.id.action_share) {
            status.setText("Share tapped");
            return true;
        } else if (id == R.id.action_settings) {
            Toast.makeText(this, "Settings (overflow menu)", Toast.LENGTH_SHORT).show();
            return true;
        }
        return super.onOptionsItemSelected(item);
    }
}
