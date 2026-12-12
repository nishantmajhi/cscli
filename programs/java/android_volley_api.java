/* Course: CSC484 Mobile Application Development
 * Lab: API implementation - working with Volley: a RequestQueue, a JsonArrayRequest (GET)
 * whose JSON response is parsed into a list, and a JsonObjectRequest (POST) with a body.
 * Volley delivers responses on the main thread, so the UI can be updated directly.
 * Test API: https://jsonplaceholder.typicode.com (free fake REST API).
 * Needs implementation 'com.android.volley:volley:1.2.1', AppCompat, and
 * <uses-permission android:name="android.permission.INTERNET"/> (xml/android_manifest.xml).
 * Layout: xml/android_volley_api_layout.xml -> res/layout/. minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.widget.ArrayAdapter;
import android.widget.ListView;
import android.widget.ProgressBar;
import android.widget.TextView;
import android.view.View;
import androidx.appcompat.app.AppCompatActivity;
import com.android.volley.Request;
import com.android.volley.RequestQueue;
import com.android.volley.toolbox.JsonArrayRequest;
import com.android.volley.toolbox.JsonObjectRequest;
import com.android.volley.toolbox.Volley;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONException;
import org.json.JSONObject;

public class android_volley_api extends AppCompatActivity {
    static final String BASE = "https://jsonplaceholder.typicode.com";
    private RequestQueue queue;
    private TextView status;
    private ProgressBar progress;
    private ArrayAdapter<String> adapter;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_volley_api_layout);
        status = findViewById(R.id.tv_api_status);
        progress = findViewById(R.id.pb_api);
        ListView list = findViewById(R.id.list_api);
        adapter = new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, new ArrayList<>());
        list.setAdapter(adapter);
        queue = Volley.newRequestQueue(this);                 // one queue per app/activity

        findViewById(R.id.btn_api_get).setOnClickListener(v -> loadUsers());
        findViewById(R.id.btn_api_post).setOnClickListener(v -> createPost());
    }

    private void loadUsers() {
        progress.setVisibility(View.VISIBLE);
        JsonArrayRequest request = new JsonArrayRequest(Request.Method.GET, BASE + "/users", null,
                response -> {                                  // success: a JSONArray
                    progress.setVisibility(View.GONE);
                    List<String> users = new ArrayList<>();
                    try {
                        for (int i = 0; i < response.length(); i++) {
                            JSONObject u = response.getJSONObject(i);
                            users.add(u.getString("name") + " (" + u.getJSONObject("address").getString("city") + ")");
                        }
                    } catch (JSONException e) {
                        status.setText("Bad JSON: " + e.getMessage());
                        return;
                    }
                    adapter.clear();
                    adapter.addAll(users);
                    status.setText("GET /users: " + users.size() + " users");
                },
                error -> {                                     // network error, timeout, HTTP error
                    progress.setVisibility(View.GONE);
                    status.setText("Error: " + error);
                });
        request.setTag(this);
        queue.add(request);                                    // runs on Volley's worker threads
    }

    private void createPost() {
        JSONObject body = new JSONObject();
        try {
            body.put("title", "Volley lab");
            body.put("body", "Posted from CSC484");
            body.put("userId", 1);
        } catch (JSONException e) {
            return;
        }
        JsonObjectRequest request = new JsonObjectRequest(Request.Method.POST, BASE + "/posts", body,
                response -> status.setText("POST /posts created id " + response.optInt("id")),
                error -> status.setText("POST failed: " + error));
        queue.add(request);
    }

    @Override
    protected void onStop() {
        super.onStop();
        queue.cancelAll(this);                                 // do not deliver to a hidden screen
    }
}
