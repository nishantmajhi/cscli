/* Course: CSC484 Mobile Application Development
 * Lab: Basic concept of Android application architecture - the launcher (MAIN/LAUNCHER)
 * activity of the lab app: a ListView of every android_* demo; tapping a row starts that
 * activity with an explicit intent. Shows how one app is made of many activities that are
 * all declared in AndroidManifest.xml (xml/android_manifest.xml).
 * Android Studio: package com.example.csit; the screen is built in code (no layout file).
 * Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.content.Intent;
import android.os.Bundle;
import android.widget.ArrayAdapter;
import android.widget.ListView;
import androidx.appcompat.app.AppCompatActivity;

public class android_main_menu extends AppCompatActivity {
    static final String[] TITLES = {
        "LinearLayout", "RelativeLayout", "ConstraintLayout", "Toolbar", "ListView", "RecyclerView",
        "GridView", "ScrollView", "ViewPager + Tabs", "Form validation", "Alert dialogs", "Toast",
        "Popup", "Shared preferences", "Option menu", "Context menu", "Activity life cycle",
        "Explicit intent", "Implicit intent", "Fragments", "Theme and style", "SQLite CRUD",
        "Volley API", "Retrofit API", "Threads and Handler", "JSON parsing", "Google Maps",
        "GPS location", "Content provider", "Send SMS", "Voice UI (TTS / speech)"};
    static final Class<?>[] SCREENS = {
        android_linear_layout.class, android_relative_layout.class, android_constraint_layout.class,
        android_toolbar.class, android_list_view.class, android_recycler_view.class, android_grid_view.class,
        android_scroll_view.class, android_view_pager_tabs.class, android_form_validation.class,
        android_alert_dialog.class, android_toast.class, android_popup.class, android_shared_preferences.class,
        android_option_menu.class, android_context_menu.class, android_activity_lifecycle.class,
        android_explicit_intent.class, android_implicit_intent.class, android_fragment.class,
        android_theme_style.class, android_sqlite_crud.class, android_volley_api.class,
        android_retrofit_api.class, android_thread_handler.class, android_json_parsing.class,
        android_google_maps.class, android_gps_location.class, android_content_provider.class,
        android_send_sms.class, android_voice_ui.class};

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        ListView list = new ListView(this);                         // UI built in Java instead of XML
        list.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, TITLES));
        list.setOnItemClickListener((parent, view, position, id) ->
                startActivity(new Intent(this, SCREENS[position])));
        setContentView(list);
        setTitle("CSC484 Android Lab");
    }
}
