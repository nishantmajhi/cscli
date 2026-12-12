/* Course: CSC484 Mobile Application Development
 * Lab: Menu - option menu (app bar overflow) inflated from xml/android_option_menu_menu.xml,
 * with a sub-menu, a checkable item, and items enabled/hidden in onPrepareOptionsMenu().
 * Android Studio: copy the layout xml/android_option_menu_layout.xml to res/layout/ and the
 * menu to res/menu/android_option_menu_menu.xml. Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.view.Menu;
import android.view.MenuItem;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;

public class android_option_menu extends AppCompatActivity {
    private TextView text;
    private boolean loggedIn = false;
    private boolean notifications = true;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_option_menu_layout);
        text = findViewById(R.id.tv_menu_text);
    }

    @Override
    public boolean onCreateOptionsMenu(Menu menu) {               // called once
        getMenuInflater().inflate(R.menu.android_option_menu_menu, menu);
        return true;
    }

    @Override
    public boolean onPrepareOptionsMenu(Menu menu) {              // called each time before showing
        menu.findItem(R.id.menu_login).setVisible(!loggedIn);
        menu.findItem(R.id.menu_logout).setVisible(loggedIn);
        menu.findItem(R.id.menu_profile).setEnabled(loggedIn);
        menu.findItem(R.id.menu_notifications).setChecked(notifications);
        return super.onPrepareOptionsMenu(menu);
    }

    @Override
    public boolean onOptionsItemSelected(MenuItem item) {
        int id = item.getItemId();
        if (id == R.id.menu_login || id == R.id.menu_logout) {
            loggedIn = !loggedIn;
            invalidateOptionsMenu();                                  // rebuild with new state
            text.setText(loggedIn ? "Logged in" : "Logged out");
        } else if (id == R.id.menu_profile) {
            text.setText("Profile opened");
        } else if (id == R.id.menu_notifications) {
            notifications = !item.isChecked();
            item.setChecked(notifications);
            text.setText("Notifications " + (notifications ? "on" : "off"));
        } else if (id == R.id.menu_sort_name || id == R.id.menu_sort_date) {
            text.setText("Sorted by " + item.getTitle());
        } else if (id == R.id.menu_about) {
            text.setText("CSC484 option menu demo");
        } else {
            return super.onOptionsItemSelected(item);
        }
        return true;
    }
}
