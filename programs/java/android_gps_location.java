/* Course: CSC484 Mobile Application Development
 * Lab: Google Play Service - GPS (Unit 8: data acquisition of location information)
 * Asks for the ACCESS_FINE_LOCATION runtime permission, reads the last known location and
 * then receives periodic updates from the FusedLocationProviderClient (GPS + Wi-Fi + cell),
 * showing latitude, longitude, accuracy and the distance to Tribhuvan University.
 * Needs implementation 'com.google.android.gms:play-services-location:21.0.1', the location
 * permissions in the manifest (xml/android_manifest.xml) and the layout
 * xml/android_gps_location_layout.xml. minSdk 24.
 */
package com.example.csit;

import android.Manifest;
import android.annotation.SuppressLint;
import android.content.pm.PackageManager;
import android.location.Location;
import android.os.Bundle;
import android.os.Looper;
import android.widget.TextView;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;
import com.google.android.gms.location.FusedLocationProviderClient;
import com.google.android.gms.location.LocationCallback;
import com.google.android.gms.location.LocationRequest;
import com.google.android.gms.location.LocationResult;
import com.google.android.gms.location.LocationServices;
import com.google.android.gms.location.Priority;

public class android_gps_location extends AppCompatActivity {
    private FusedLocationProviderClient client;
    private TextView text;
    private final Location university = new Location("fixed");

    // Called with every new location fix
    private final LocationCallback callback = new LocationCallback() {
        @Override
        public void onLocationResult(@NonNull LocationResult result) {
            Location loc = result.getLastLocation();
            if (loc != null) show("Update", loc);
        }
    };

    private final ActivityResultLauncher<String> permission = registerForActivityResult(
            new ActivityResultContracts.RequestPermission(), granted -> {
                if (granted) {
                    startUpdates();
                } else {
                    text.setText("Location permission denied");
                }
            });

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_gps_location_layout);
        text = findViewById(R.id.tv_location);
        university.setLatitude(27.6815);
        university.setLongitude(85.2866);
        client = LocationServices.getFusedLocationProviderClient(this);
        findViewById(R.id.btn_locate).setOnClickListener(v -> {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
                    == PackageManager.PERMISSION_GRANTED) {
                startUpdates();
            } else {
                permission.launch(Manifest.permission.ACCESS_FINE_LOCATION);   // runtime permission dialog
            }
        });
    }

    @SuppressLint("MissingPermission")                         // checked before this is called
    private void startUpdates() {
        client.getLastLocation().addOnSuccessListener(loc -> {
            if (loc != null) show("Last known", loc);
        });
        LocationRequest request = new LocationRequest.Builder(Priority.PRIORITY_HIGH_ACCURACY, 5000)  // every 5 s
                .setMinUpdateDistanceMeters(5)
                .build();
        client.requestLocationUpdates(request, callback, Looper.getMainLooper());
        text.setText("Waiting for GPS fix...");
    }

    private void show(String label, Location loc) {
        text.setText(String.format("%s location%nLatitude: %.6f%nLongitude: %.6f%nAccuracy: %.0f m%n"
                        + "Provider: %s%nDistance to TU Kirtipur: %.2f km",
                label, loc.getLatitude(), loc.getLongitude(), loc.getAccuracy(), loc.getProvider(),
                loc.distanceTo(university) / 1000));
    }

    @Override
    protected void onPause() {
        super.onPause();
        client.removeLocationUpdates(callback);                // save battery when not visible
    }
}
