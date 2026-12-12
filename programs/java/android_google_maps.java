/* Course: CSC484 Mobile Application Development
 * Lab: Google Play Service - Maps (Unit 8: Location and sensing, location based services)
 * A SupportMapFragment shows a Google Map; when it is ready (OnMapReadyCallback) we add
 * markers for some places, draw a polyline between them, move the camera, change the map
 * type, and add a marker wherever the user long-presses.
 * Needs implementation 'com.google.android.gms:play-services-maps:18.2.0', a Maps API key in
 * the manifest (<meta-data android:name="com.google.android.geo.API_KEY" .../>, see
 * xml/android_manifest.xml) and the layout xml/android_google_maps_layout.xml. minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.widget.Toast;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import com.google.android.gms.maps.CameraUpdateFactory;
import com.google.android.gms.maps.GoogleMap;
import com.google.android.gms.maps.OnMapReadyCallback;
import com.google.android.gms.maps.SupportMapFragment;
import com.google.android.gms.maps.model.BitmapDescriptorFactory;
import com.google.android.gms.maps.model.LatLng;
import com.google.android.gms.maps.model.MarkerOptions;
import com.google.android.gms.maps.model.PolylineOptions;

public class android_google_maps extends AppCompatActivity implements OnMapReadyCallback {
    static final LatLng TU_KIRTIPUR = new LatLng(27.6815, 85.2866);
    static final LatLng PATAN = new LatLng(27.6727, 85.3253);
    static final LatLng THAMEL = new LatLng(27.7154, 85.3123);
    private GoogleMap map;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_google_maps_layout);
        SupportMapFragment fragment = (SupportMapFragment) getSupportFragmentManager().findFragmentById(R.id.map);
        if (fragment != null) {
            fragment.getMapAsync(this);                       // loads the map in the background
        }
        findViewById(R.id.btn_map_type).setOnClickListener(v -> {
            if (map == null) return;
            map.setMapType(map.getMapType() == GoogleMap.MAP_TYPE_NORMAL
                    ? GoogleMap.MAP_TYPE_HYBRID : GoogleMap.MAP_TYPE_NORMAL);
        });
    }

    @Override
    public void onMapReady(@NonNull GoogleMap googleMap) {
        map = googleMap;
        map.getUiSettings().setZoomControlsEnabled(true);
        map.addMarker(new MarkerOptions().position(TU_KIRTIPUR).title("Tribhuvan University").snippet("Kirtipur"));
        map.addMarker(new MarkerOptions().position(PATAN).title("Patan Durbar Square")
                .icon(BitmapDescriptorFactory.defaultMarker(BitmapDescriptorFactory.HUE_AZURE)));
        map.addMarker(new MarkerOptions().position(THAMEL).title("Thamel"));
        map.addPolyline(new PolylineOptions().add(TU_KIRTIPUR, PATAN, THAMEL).width(8f));
        map.moveCamera(CameraUpdateFactory.newLatLngZoom(TU_KIRTIPUR, 12f));

        map.setOnMapLongClickListener(point -> {
            map.addMarker(new MarkerOptions().position(point).title(String.format("%.4f, %.4f", point.latitude, point.longitude)));
            map.animateCamera(CameraUpdateFactory.newLatLng(point));
        });
        map.setOnMarkerClickListener(marker -> {
            Toast.makeText(this, marker.getTitle(), Toast.LENGTH_SHORT).show();
            return false;                                     // false: also show the info window
        });
    }
}
