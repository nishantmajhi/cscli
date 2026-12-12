/* Course: CSC484 Mobile Application Development
 * Lab: List view - ListView with an ArrayAdapter, item click and long click, and adding
 * items at run time (adapter.notifyDataSetChanged()).
 * Android Studio: copy to app/src/main/java/com/example/csit/, the layout
 * xml/android_list_view_layout.xml to res/layout/, and declare it in AndroidManifest.xml.
 * Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.widget.ArrayAdapter;
import android.widget.EditText;
import android.widget.ListView;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class android_list_view extends AppCompatActivity {
    private final List<String> subjects = new ArrayList<>(Arrays.asList(
            "Advanced Java Programming", "Data Warehousing and Data Mining", "Principles of Management",
            "Distributed Networking", "Mobile Application Development", "Real Time Systems"));

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_list_view_layout);
        ListView list = findViewById(R.id.list_subjects);
        // The adapter turns each String into a row view using a built-in row layout
        ArrayAdapter<String> adapter = new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, subjects);
        list.setAdapter(adapter);

        list.setOnItemClickListener((parent, view, position, id) ->
                Toast.makeText(this, "Selected: " + subjects.get(position), Toast.LENGTH_SHORT).show());
        list.setOnItemLongClickListener((parent, view, position, id) -> {
            String removed = subjects.remove(position);
            adapter.notifyDataSetChanged();                       // refresh the list
            Toast.makeText(this, "Removed " + removed, Toast.LENGTH_SHORT).show();
            return true;                                          // event consumed
        });

        EditText input = findViewById(R.id.et_subject);
        findViewById(R.id.btn_add_subject).setOnClickListener(v -> {
            String s = input.getText().toString().trim();
            if (!s.isEmpty()) {
                subjects.add(s);
                adapter.notifyDataSetChanged();
                input.setText("");
            }
        });
    }
}
