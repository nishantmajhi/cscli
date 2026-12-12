/* Course: CSC484 Mobile Application Development
 * Lab: Grid view - GridView with a custom BaseAdapter that builds each cell (icon + label)
 * in code; tapping a cell shows which one was chosen.
 * Android Studio: copy to app/src/main/java/com/example/csit/ and the layout
 * xml/android_grid_view_layout.xml to res/layout/. Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.content.Context;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.GridView;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.ImageView;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;

public class android_grid_view extends AppCompatActivity {
    static final String[] LABELS = {"Camera", "Gallery", "Call", "Map", "Search", "Share",
                                    "Calendar", "Email", "Settings"};
    static final int[] ICONS = {android.R.drawable.ic_menu_camera, android.R.drawable.ic_menu_gallery,
            android.R.drawable.ic_menu_call, android.R.drawable.ic_menu_mapmode, android.R.drawable.ic_menu_search,
            android.R.drawable.ic_menu_share, android.R.drawable.ic_menu_my_calendar, android.R.drawable.ic_dialog_email,
            android.R.drawable.ic_menu_preferences};

    // BaseAdapter: we supply the count, the items and a view for each position
    static class IconAdapter extends BaseAdapter {
        private final Context context;

        IconAdapter(Context context) { this.context = context; }

        @Override public int getCount() { return LABELS.length; }
        @Override public Object getItem(int position) { return LABELS[position]; }
        @Override public long getItemId(int position) { return position; }

        @Override
        public View getView(int position, View convertView, ViewGroup parent) {
            LinearLayout cell = (LinearLayout) convertView;          // reuse a recycled cell if any
            if (cell == null) {
                cell = new LinearLayout(context);
                cell.setOrientation(LinearLayout.VERTICAL);
                cell.setGravity(Gravity.CENTER);
                cell.setPadding(8, 24, 8, 24);
                cell.addView(new ImageView(context));
                cell.addView(new TextView(context));
            }
            ((ImageView) cell.getChildAt(0)).setImageResource(ICONS[position]);
            TextView label = (TextView) cell.getChildAt(1);
            label.setText(LABELS[position]);
            label.setGravity(Gravity.CENTER);
            return cell;
        }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_grid_view_layout);
        GridView grid = findViewById(R.id.grid_apps);
        grid.setAdapter(new IconAdapter(this));
        grid.setOnItemClickListener((parent, view, position, id) ->
                Toast.makeText(this, LABELS[position] + " tapped", Toast.LENGTH_SHORT).show());
    }
}
