/* Course: CSC484 Mobile Application Development
 * Lab: API implementation - working with Retrofit: the REST API is described by a Java
 * interface with annotations (@GET, @POST, @Path, @Query, @Body), Gson converts JSON to
 * model classes, and enqueue() runs the call in the background with a Callback.
 * Reuses the layout xml/android_volley_api_layout.xml (same screen as the Volley example).
 * Needs implementation 'com.squareup.retrofit2:retrofit:2.9.0' and
 * 'com.squareup.retrofit2:converter-gson:2.9.0', AppCompat, and the INTERNET permission. minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.view.View;
import android.widget.ArrayAdapter;
import android.widget.ListView;
import android.widget.ProgressBar;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import java.util.ArrayList;
import java.util.List;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;
import retrofit2.Retrofit;
import retrofit2.converter.gson.GsonConverterFactory;
import retrofit2.http.Body;
import retrofit2.http.GET;
import retrofit2.http.POST;
import retrofit2.http.Path;
import retrofit2.http.Query;

public class android_retrofit_api extends AppCompatActivity {
    // Models: field names match the JSON keys
    public static class Post {
        int id;
        int userId;
        String title;
        String body;

        Post() { }                                     // used by Gson when parsing responses

        Post(int userId, String title, String body) {
            this.userId = userId;
            this.title = title;
            this.body = body;
        }
    }

    // The API description; Retrofit generates the implementation
    interface JsonPlaceholderApi {
        @GET("posts")
        Call<List<Post>> postsOfUser(@Query("userId") int userId);       // /posts?userId=1

        @GET("posts/{id}")
        Call<Post> post(@Path("id") int id);                             // /posts/5

        @POST("posts")
        Call<Post> create(@Body Post post);                              // JSON body
    }

    private TextView status;
    private ProgressBar progress;
    private ArrayAdapter<String> adapter;
    private JsonPlaceholderApi api;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_volley_api_layout);
        status = findViewById(R.id.tv_api_status);
        progress = findViewById(R.id.pb_api);
        ListView list = findViewById(R.id.list_api);
        adapter = new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, new ArrayList<>());
        list.setAdapter(adapter);

        Retrofit retrofit = new Retrofit.Builder()
                .baseUrl("https://jsonplaceholder.typicode.com/")      // must end with /
                .addConverterFactory(GsonConverterFactory.create())
                .build();
        api = retrofit.create(JsonPlaceholderApi.class);

        findViewById(R.id.btn_api_get).setOnClickListener(v -> loadPosts());
        findViewById(R.id.btn_api_post).setOnClickListener(v -> createPost());
    }

    private void loadPosts() {
        progress.setVisibility(View.VISIBLE);
        api.postsOfUser(1).enqueue(new Callback<List<Post>>() {          // asynchronous
            @Override
            public void onResponse(@NonNull Call<List<Post>> call, @NonNull Response<List<Post>> response) {
                progress.setVisibility(View.GONE);
                if (!response.isSuccessful() || response.body() == null) {
                    status.setText("HTTP " + response.code());
                    return;
                }
                adapter.clear();
                for (Post p : response.body()) adapter.add(p.id + ". " + p.title);
                status.setText("GET /posts?userId=1: " + response.body().size() + " posts");
            }

            @Override
            public void onFailure(@NonNull Call<List<Post>> call, @NonNull Throwable t) {
                progress.setVisibility(View.GONE);
                status.setText("Network error: " + t.getMessage());
            }
        });
    }

    private void createPost() {
        api.create(new Post(1, "Retrofit lab", "Posted from CSC484")).enqueue(new Callback<Post>() {
            @Override
            public void onResponse(@NonNull Call<Post> call, @NonNull Response<Post> response) {
                Post p = response.body();
                status.setText(p == null ? "HTTP " + response.code() : "Created post id " + p.id + ": " + p.title);
            }

            @Override
            public void onFailure(@NonNull Call<Post> call, @NonNull Throwable t) {
                status.setText("POST failed: " + t.getMessage());
            }
        });
    }
}
