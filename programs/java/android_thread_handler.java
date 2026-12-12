/* Course: CSC484 Mobile Application Development
 * Lab: Advanced - Thread: long work must not run on the main (UI) thread, and views may only
 * be touched from it. Shows (1) a plain Thread + runOnUiThread, (2) an ExecutorService +
 * Handler(Looper.getMainLooper()) - the modern replacement for the deprecated AsyncTask -
 * with progress updates and cancellation, and (3) what NOT to do (freezing the UI).
 * Android Studio: copy the layout xml/android_thread_handler_layout.xml to res/layout/.
 * Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.widget.ProgressBar;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

public class android_thread_handler extends AppCompatActivity {
    private final ExecutorService executor = Executors.newSingleThreadExecutor();
    private final Handler mainHandler = new Handler(Looper.getMainLooper());   // posts to the UI thread
    private Future<?> task;
    private TextView status;
    private ProgressBar bar;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_thread_handler_layout);
        status = findViewById(R.id.tv_thread_status);
        bar = findViewById(R.id.pb_thread);

        // (1) A plain background thread
        findViewById(R.id.btn_thread).setOnClickListener(v -> new Thread(() -> {
            long sum = 0;
            for (int i = 1; i <= 50_000_000; i++) sum += i;      // heavy work off the UI thread
            final long result = sum;
            runOnUiThread(() -> status.setText("Thread finished: sum = " + result));
        }).start());

        // (2) Executor + Handler with progress (what AsyncTask used to do)
        findViewById(R.id.btn_executor).setOnClickListener(v -> {
            if (task != null && !task.isDone()) return;
            bar.setProgress(0);
            status.setText("Downloading...");
            task = executor.submit(() -> {
                for (int p = 0; p <= 100; p += 5) {
                    if (Thread.currentThread().isInterrupted()) {
                        mainHandler.post(() -> status.setText("Cancelled"));
                        return;
                    }
                    SystemClock.sleep(100);                       // simulated network I/O
                    final int progress = p;
                    mainHandler.post(() -> bar.setProgress(progress));   // like onProgressUpdate
                }
                mainHandler.post(() -> status.setText("Download complete"));   // like onPostExecute
            });
        });
        findViewById(R.id.btn_cancel).setOnClickListener(v -> {
            if (task != null) task.cancel(true);                  // interrupts the worker thread
        });

        // (3) Wrong: sleeping on the main thread freezes the UI (ANR after about 5 s)
        findViewById(R.id.btn_block).setOnClickListener(v -> {
            SystemClock.sleep(3000);
            status.setText("The UI was frozen for 3 s - never block the main thread");
        });

        // A delayed task on the main thread
        mainHandler.postDelayed(() -> status.setText("Ready (posted with a 1 s delay)"), 1000);
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        executor.shutdownNow();                                   // stop work when the screen goes away
        mainHandler.removeCallbacksAndMessages(null);
    }
}
