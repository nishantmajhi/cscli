/* Course: CSC484 Mobile Application Development
 * Unit 7: Synchronization and replication of mobile data - working with the content provider
 * Reads the phone's contacts through the Contacts content provider with a ContentResolver
 * query (projection, selection, sort order) after asking for the READ_CONTACTS permission,
 * and shows them in a ListView.
 * Needs <uses-permission android:name="android.permission.READ_CONTACTS"/> (xml/android_manifest.xml);
 * reuses the layout xml/android_context_menu_layout.xml (a ListView). AppCompat; minSdk 24.
 */
package com.example.csit;

import android.Manifest;
import android.content.ContentResolver;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.os.Bundle;
import android.provider.ContactsContract;
import android.widget.ArrayAdapter;
import android.widget.ListView;
import android.widget.Toast;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;
import java.util.ArrayList;
import java.util.List;

public class android_content_provider extends AppCompatActivity {
    private ArrayAdapter<String> adapter;

    private final ActivityResultLauncher<String> permission = registerForActivityResult(
            new ActivityResultContracts.RequestPermission(), granted -> {
                if (granted) loadContacts();
                else Toast.makeText(this, "Permission denied", Toast.LENGTH_SHORT).show();
            });

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_context_menu_layout);
        ListView list = findViewById(R.id.list_contacts);
        adapter = new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, new ArrayList<>());
        list.setAdapter(adapter);
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CONTACTS) == PackageManager.PERMISSION_GRANTED) {
            loadContacts();
        } else {
            permission.launch(Manifest.permission.READ_CONTACTS);
        }
    }

    private void loadContacts() {
        ContentResolver resolver = getContentResolver();
        String[] projection = {                                       // columns we want
                ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
                ContactsContract.CommonDataKinds.Phone.NUMBER};
        List<String> rows = new ArrayList<>();
        try (Cursor c = resolver.query(
                ContactsContract.CommonDataKinds.Phone.CONTENT_URI,       // content://com.android.contacts/data/phones
                projection,
                null, null,                                               // selection and its arguments (all rows)
                ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME + " ASC")) {
            if (c != null) {
                int nameCol = c.getColumnIndexOrThrow(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME);
                int numberCol = c.getColumnIndexOrThrow(ContactsContract.CommonDataKinds.Phone.NUMBER);
                while (c.moveToNext()) {
                    rows.add(c.getString(nameCol) + "\n" + c.getString(numberCol));
                }
            }
        }
        adapter.clear();
        adapter.addAll(rows);
        setTitle(rows.size() + " phone numbers");
    }
}
