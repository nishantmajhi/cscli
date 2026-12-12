/* Course: CSC484 Mobile Application Development
 * Lab: Concept of Android layouts - ConstraintLayout (designing for different screen sizes)
 * A profile card laid out with constraints, a guideline and a horizontal chain
 * (xml/android_constraint_layout_layout.xml); the Follow button toggles its text.
 * Android Studio: copy to app/src/main/java/com/example/csit/ and the layout to res/layout/;
 * needs androidx.constraintlayout:constraintlayout and AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.widget.Button;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;

public class android_constraint_layout extends AppCompatActivity {
    private boolean following = false;
    private int followers = 120;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_constraint_layout_layout);
        Button follow = findViewById(R.id.btn_follow);
        TextView count = findViewById(R.id.tv_followers);
        count.setText(followers + " followers");
        follow.setOnClickListener(v -> {
            following = !following;
            followers += following ? 1 : -1;
            follow.setText(following ? "Unfollow" : "Follow");
            count.setText(followers + " followers");
        });
    }
}
