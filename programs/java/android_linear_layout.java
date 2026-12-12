/* Course: CSC484 Mobile Application Development
 * Lab: Concept of Android layouts - LinearLayout (Unit 3: User Interfaces, using UI widgets)
 * Loads xml/android_linear_layout_layout.xml (vertical and horizontal LinearLayouts,
 * layout_weight) and handles the button's click event to add two numbers.
 * Android Studio: copy to app/src/main/java/com/example/csit/ and the layout to
 * app/src/main/res/layout/android_linear_layout_layout.xml; declare it in the manifest
 * (xml/android_manifest.xml). Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;

public class android_linear_layout extends AppCompatActivity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_linear_layout_layout);   // inflate the XML layout

        EditText first = findViewById(R.id.et_first);
        EditText second = findViewById(R.id.et_second);
        TextView result = findViewById(R.id.tv_result);
        Button add = findViewById(R.id.btn_add);

        add.setOnClickListener(v -> {                             // event-driven programming
            try {
                double a = Double.parseDouble(first.getText().toString());
                double b = Double.parseDouble(second.getText().toString());
                result.setText("Sum = " + (a + b));
            } catch (NumberFormatException e) {
                result.setText("Please enter two numbers");
            }
        });
        findViewById(R.id.btn_clear).setOnClickListener(v -> {
            first.setText("");
            second.setText("");
            result.setText("");
        });
    }
}
