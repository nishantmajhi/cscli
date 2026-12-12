/* Course: CSC484 Mobile Application Development
 * Lab: Alert Dialogs - AlertDialog with positive/negative/neutral buttons, a single-choice
 * list, a multi-choice list, a dialog with a custom input view, and a DatePickerDialog.
 * Android Studio: copy to app/src/main/java/com/example/csit/ and the layout
 * xml/android_alert_dialog_layout.xml to res/layout/. Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.app.DatePickerDialog;
import android.os.Bundle;
import android.text.InputType;
import android.widget.EditText;
import android.widget.TextView;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.List;

public class android_alert_dialog extends AppCompatActivity {
    private TextView result;
    private int chosenColour = 0;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_alert_dialog_layout);
        result = findViewById(R.id.tv_dialog_result);

        // 1. Confirmation dialog built with AlertDialog.Builder
        findViewById(R.id.btn_confirm).setOnClickListener(v -> new AlertDialog.Builder(this)
                .setTitle("Delete record")
                .setMessage("Are you sure you want to delete this record?")
                .setIcon(android.R.drawable.ic_dialog_alert)
                .setPositiveButton("Delete", (d, which) -> result.setText("Record deleted"))
                .setNegativeButton("Cancel", (d, which) -> result.setText("Cancelled"))
                .setNeutralButton("Later", (d, which) -> result.setText("Ask again later"))
                .setCancelable(false)                       // back button / outside tap do not close it
                .show());

        // 2. Single-choice list
        String[] colours = {"Red", "Green", "Blue"};
        findViewById(R.id.btn_single).setOnClickListener(v -> new AlertDialog.Builder(this)
                .setTitle("Pick a colour")
                .setSingleChoiceItems(colours, chosenColour, (d, which) -> chosenColour = which)
                .setPositiveButton("OK", (d, which) -> result.setText("Colour: " + colours[chosenColour]))
                .show());

        // 3. Multi-choice list
        String[] hobbies = {"Reading", "Coding", "Football", "Music"};
        boolean[] checked = new boolean[hobbies.length];
        findViewById(R.id.btn_multi).setOnClickListener(v -> new AlertDialog.Builder(this)
                .setTitle("Hobbies")
                .setMultiChoiceItems(hobbies, checked, (d, which, isChecked) -> checked[which] = isChecked)
                .setPositiveButton("Done", (d, which) -> {
                    List<String> picked = new ArrayList<>();
                    for (int i = 0; i < hobbies.length; i++) if (checked[i]) picked.add(hobbies[i]);
                    result.setText("Hobbies: " + picked);
                })
                .show());

        // 4. Custom view: an EditText inside the dialog
        findViewById(R.id.btn_input).setOnClickListener(v -> {
            EditText input = new EditText(this);
            input.setInputType(InputType.TYPE_CLASS_TEXT);
            input.setHint("Your name");
            new AlertDialog.Builder(this)
                    .setTitle("Enter name")
                    .setView(input)
                    .setPositiveButton("OK", (d, which) -> result.setText("Hello, " + input.getText()))
                    .setNegativeButton("Cancel", null)
                    .show();
        });

        // 5. Date picker dialog
        findViewById(R.id.btn_date).setOnClickListener(v -> {
            Calendar c = Calendar.getInstance();
            new DatePickerDialog(this, (picker, y, m, d) -> result.setText("Date: " + y + "-" + (m + 1) + "-" + d),
                    c.get(Calendar.YEAR), c.get(Calendar.MONTH), c.get(Calendar.DAY_OF_MONTH)).show();
        });
    }
}
