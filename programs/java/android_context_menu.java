/* Course: CSC484 Mobile Application Development
 * Lab: Menu - context menu (long press on a list item) with registerForContextMenu(),
 * onCreateContextMenu() and onContextItemSelected(); AdapterContextMenuInfo tells which row.
 * Android Studio: copy the layout xml/android_context_menu_layout.xml to res/layout/ and the
 * menu to res/menu/android_context_menu_menu.xml. Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.view.ContextMenu;
import android.view.MenuItem;
import android.view.View;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.ListView;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class android_context_menu extends AppCompatActivity {
    private final List<String> contacts = new ArrayList<>(Arrays.asList("Ram", "Sita", "Hari", "Gita", "Shyam"));
    private ArrayAdapter<String> adapter;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_context_menu_layout);
        ListView list = findViewById(R.id.list_contacts);
        adapter = new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, contacts);
        list.setAdapter(adapter);
        registerForContextMenu(list);                              // long press opens the context menu
    }

    @Override
    public void onCreateContextMenu(ContextMenu menu, View v, ContextMenu.ContextMenuInfo menuInfo) {
        super.onCreateContextMenu(menu, v, menuInfo);
        getMenuInflater().inflate(R.menu.android_context_menu_menu, menu);
        AdapterView.AdapterContextMenuInfo info = (AdapterView.AdapterContextMenuInfo) menuInfo;
        menu.setHeaderTitle(contacts.get(info.position));
    }

    @Override
    public boolean onContextItemSelected(MenuItem item) {
        AdapterView.AdapterContextMenuInfo info = (AdapterView.AdapterContextMenuInfo) item.getMenuInfo();
        int pos = info.position;
        int id = item.getItemId();
        if (id == R.id.ctx_call) {
            Toast.makeText(this, "Calling " + contacts.get(pos), Toast.LENGTH_SHORT).show();
        } else if (id == R.id.ctx_sms) {
            Toast.makeText(this, "SMS to " + contacts.get(pos), Toast.LENGTH_SHORT).show();
        } else if (id == R.id.ctx_delete) {
            Toast.makeText(this, contacts.remove(pos) + " deleted", Toast.LENGTH_SHORT).show();
            adapter.notifyDataSetChanged();
        } else {
            return super.onContextItemSelected(item);
        }
        return true;
    }
}
