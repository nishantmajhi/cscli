/* Course: CSC484 Mobile Application Development
 * Lab: Recycler view - RecyclerView with a custom Adapter and ViewHolder, a model class,
 * a LinearLayoutManager, click handling and inserting/removing items with animations.
 * Row layout: xml/android_recycler_view_item.xml; screen: xml/android_recycler_view_layout.xml.
 * Android Studio: copy both layouts to res/layout/; needs androidx.recyclerview:recyclerview,
 * com.google.android.material (FloatingActionButton) and AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import android.widget.Toast;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.DividerItemDecoration;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import java.util.ArrayList;
import java.util.List;

public class android_recycler_view extends AppCompatActivity {
    // Model
    static class Student {
        final String name;
        final String program;
        final int roll;

        Student(int roll, String name, String program) {
            this.roll = roll;
            this.name = name;
            this.program = program;
        }
    }

    interface OnStudentClick {
        void onClick(int position);
    }

    // Adapter: creates ViewHolders and binds data to them; views are recycled while scrolling
    static class StudentAdapter extends RecyclerView.Adapter<StudentAdapter.Holder> {
        private final List<Student> items;
        private final OnStudentClick listener;

        StudentAdapter(List<Student> items, OnStudentClick listener) {
            this.items = items;
            this.listener = listener;
        }

        static class Holder extends RecyclerView.ViewHolder {
            final TextView name;
            final TextView detail;

            Holder(View itemView) {
                super(itemView);
                name = itemView.findViewById(R.id.tv_item_name);       // looked up once per holder
                detail = itemView.findViewById(R.id.tv_item_detail);
            }
        }

        @NonNull
        @Override
        public Holder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
            View v = LayoutInflater.from(parent.getContext()).inflate(R.layout.android_recycler_view_item, parent, false);
            return new Holder(v);
        }

        @Override
        public void onBindViewHolder(@NonNull Holder h, int position) {
            Student s = items.get(position);
            h.name.setText(s.name);
            h.detail.setText("Roll " + s.roll + " - " + s.program);
            h.itemView.setOnClickListener(v -> listener.onClick(h.getBindingAdapterPosition()));
        }

        @Override
        public int getItemCount() {
            return items.size();
        }
    }

    private final List<Student> students = new ArrayList<>();
    private int nextRoll = 1;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_recycler_view_layout);
        String[] names = {"Asha", "Bikash", "Chandra", "Dipa", "Esha", "Gopal", "Hari", "Indira", "Jeevan", "Kamala"};
        for (String n : names) students.add(new Student(nextRoll++, n, "BSc CSIT"));

        RecyclerView rv = findViewById(R.id.rv_students);
        rv.setLayoutManager(new LinearLayoutManager(this));             // vertical list
        rv.addItemDecoration(new DividerItemDecoration(this, DividerItemDecoration.VERTICAL));
        StudentAdapter adapter = new StudentAdapter(students, position -> {
            if (position == RecyclerView.NO_POSITION) return;
            Toast.makeText(this, "Removed " + students.get(position).name, Toast.LENGTH_SHORT).show();
            students.remove(position);
            rv.getAdapter().notifyItemRemoved(position);                // animated removal
        });
        rv.setAdapter(adapter);

        findViewById(R.id.fab_add).setOnClickListener(v -> {
            students.add(0, new Student(nextRoll++, "New student " + nextRoll, "BIT"));
            adapter.notifyItemInserted(0);
            rv.scrollToPosition(0);
        });
    }
}
