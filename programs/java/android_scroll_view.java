/* Course: CSC484 Mobile Application Development
 * Lab: Scroll view - a ScrollView (vertical) holding a long article and a HorizontalScrollView
 * of chips; buttons scroll to the top/bottom with smoothScrollTo/fullScroll.
 * Android Studio: copy to app/src/main/java/com/example/csit/ and the layout
 * xml/android_scroll_view_layout.xml to res/layout/. Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.view.View;
import android.widget.ScrollView;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;

public class android_scroll_view extends AppCompatActivity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_scroll_view_layout);
        TextView article = findViewById(R.id.tv_article);
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= 40; i++) {
            sb.append("Paragraph ").append(i)
              .append(": A ScrollView can have only ONE direct child; put a LinearLayout inside it ")
              .append("when you need several views.\n\n");
        }
        article.setText(sb);

        ScrollView scroll = findViewById(R.id.scroll_main);
        findViewById(R.id.btn_bottom).setOnClickListener(v -> scroll.fullScroll(View.FOCUS_DOWN));
        findViewById(R.id.btn_top).setOnClickListener(v -> scroll.smoothScrollTo(0, 0));
    }
}
