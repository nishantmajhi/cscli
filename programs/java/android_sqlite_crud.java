/* Course: CSC484 Mobile Application Development
 * Lab: Database - SQLite overview and simple queries: a SQLiteOpenHelper that creates and
 * upgrades the database, and an activity that inserts, reads (Cursor), updates and deletes
 * student records (ContentValues + parameterised whereArgs), listing them in a ListView.
 * Android Studio: copy to app/src/main/java/com/example/csit/ and the layout
 * xml/android_sqlite_crud_layout.xml to res/layout/. Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.SQLiteDatabase;
import android.database.sqlite.SQLiteOpenHelper;
import android.os.Bundle;
import android.widget.ArrayAdapter;
import android.widget.EditText;
import android.widget.ListView;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;
import java.util.ArrayList;
import java.util.List;

public class android_sqlite_crud extends AppCompatActivity {
    // ----- the database helper -----
    static class StudentDbHelper extends SQLiteOpenHelper {
        static final String DB_NAME = "college.db";
        static final int DB_VERSION = 1;              // increase to trigger onUpgrade()

        StudentDbHelper(Context context) {
            super(context, DB_NAME, null, DB_VERSION);
        }

        @Override
        public void onCreate(SQLiteDatabase db) {    // first time only
            db.execSQL("CREATE TABLE student (_id INTEGER PRIMARY KEY AUTOINCREMENT, "
                    + "roll INTEGER UNIQUE NOT NULL, name TEXT NOT NULL, marks REAL)");
        }

        @Override
        public void onUpgrade(SQLiteDatabase db, int oldVersion, int newVersion) {
            db.execSQL("DROP TABLE IF EXISTS student");
            onCreate(db);
        }

        long insert(int roll, String name, double marks) {
            ContentValues v = new ContentValues();
            v.put("roll", roll);
            v.put("name", name);
            v.put("marks", marks);
            return getWritableDatabase().insert("student", null, v);    // -1 on error (e.g. duplicate)
        }

        int update(int roll, String name, double marks) {
            ContentValues v = new ContentValues();
            v.put("name", name);
            v.put("marks", marks);
            return getWritableDatabase().update("student", v, "roll = ?", new String[] {String.valueOf(roll)});
        }

        int delete(int roll) {
            return getWritableDatabase().delete("student", "roll = ?", new String[] {String.valueOf(roll)});
        }

        List<String> all() {
            List<String> rows = new ArrayList<>();
            try (Cursor c = getReadableDatabase().rawQuery(
                    "SELECT roll, name, marks FROM student ORDER BY roll", null)) {
                while (c.moveToNext()) {
                    rows.add(c.getInt(0) + "  " + c.getString(1) + "  " + c.getDouble(2));
                }
            }
            return rows;
        }

        String averageReport() {
            try (Cursor c = getReadableDatabase().rawQuery("SELECT COUNT(*), AVG(marks) FROM student", null)) {
                c.moveToFirst();
                return c.getInt(0) + " students, average " + String.format("%.2f", c.getDouble(1));
            }
        }
    }

    // ----- the activity -----
    private StudentDbHelper db;
    private EditText roll, name, marks;
    private ArrayAdapter<String> adapter;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_sqlite_crud_layout);
        db = new StudentDbHelper(this);
        roll = findViewById(R.id.et_db_roll);
        name = findViewById(R.id.et_db_name);
        marks = findViewById(R.id.et_db_marks);
        ListView list = findViewById(R.id.list_db);
        adapter = new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, new ArrayList<>());
        list.setAdapter(adapter);

        findViewById(R.id.btn_db_insert).setOnClickListener(v -> {
            if (!valid()) return;
            long id = db.insert(rollValue(), name.getText().toString().trim(), marksValue());
            toast(id == -1 ? "Insert failed (duplicate roll?)" : "Inserted with id " + id);
            refresh();
        });
        findViewById(R.id.btn_db_update).setOnClickListener(v -> {
            if (!valid()) return;
            toast(db.update(rollValue(), name.getText().toString().trim(), marksValue()) + " row(s) updated");
            refresh();
        });
        findViewById(R.id.btn_db_delete).setOnClickListener(v -> {
            if (roll.getText().length() == 0) { roll.setError("Roll needed"); return; }
            toast(db.delete(rollValue()) + " row(s) deleted");
            refresh();
        });
        list.setOnItemClickListener((p, view, position, id) -> {   // fill the form from a row
            String[] parts = adapter.getItem(position).split("  ");
            roll.setText(parts[0]);
            name.setText(parts[1]);
            marks.setText(parts[2]);
        });
        refresh();
    }

    private boolean valid() {
        if (roll.getText().length() == 0) { roll.setError("Roll needed"); return false; }
        if (name.getText().toString().trim().isEmpty()) { name.setError("Name needed"); return false; }
        if (marks.getText().length() == 0) { marks.setError("Marks needed"); return false; }
        return true;
    }

    private int rollValue() { return Integer.parseInt(roll.getText().toString()); }
    private double marksValue() { return Double.parseDouble(marks.getText().toString()); }

    private void refresh() {
        adapter.clear();
        adapter.addAll(db.all());
        setTitle(db.averageReport());
    }

    private void toast(String s) {
        Toast.makeText(this, s, Toast.LENGTH_SHORT).show();
    }

    @Override
    protected void onDestroy() {
        db.close();
        super.onDestroy();
    }
}
