/* Course: CSC484 Mobile Application Development
 * Lab: Popup - a PopupMenu anchored to a button (items from xml/android_popup_menu.xml)
 * and a PopupWindow showing a custom layout (xml/android_popup_window.xml) that is
 * dismissed by its Close button or by touching outside it.
 * Android Studio: copy the layouts to res/layout/ and the menu to res/menu/android_popup_menu.xml.
 * Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.PopupMenu;
import android.widget.PopupWindow;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;

public class android_popup extends AppCompatActivity {
    private TextView status;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_popup_layout);
        status = findViewById(R.id.tv_popup_status);

        View menuButton = findViewById(R.id.btn_popup_menu);
        menuButton.setOnClickListener(v -> {
            PopupMenu popup = new PopupMenu(this, v);             // anchored below the button
            popup.getMenuInflater().inflate(R.menu.android_popup_menu, popup.getMenu());
            popup.setOnMenuItemClickListener(item -> {
                status.setText("Popup menu: " + item.getTitle());
                return true;
            });
            popup.show();
        });

        findViewById(R.id.btn_popup_window).setOnClickListener(v -> {
            View content = getLayoutInflater().inflate(R.layout.android_popup_window, null);
            PopupWindow window = new PopupWindow(content, ViewGroup.LayoutParams.WRAP_CONTENT,
                    ViewGroup.LayoutParams.WRAP_CONTENT, true);         // focusable: outside touch dismisses
            window.setElevation(12f);
            content.findViewById(R.id.btn_popup_close).setOnClickListener(c -> window.dismiss());
            window.setOnDismissListener(() -> status.setText("Popup window closed"));
            window.showAtLocation(v.getRootView(), Gravity.CENTER, 0, 0);
        });
    }
}
