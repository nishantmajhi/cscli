/* Course: CSC484 Mobile Application Development
 * Lab: Advanced - JSON parsing with org.json (built into Android): JSONObject, JSONArray,
 * nested objects, optString/optInt defaults for missing keys, and building JSON back
 * (toString(2)). The input is an embedded string, as if received from a web API.
 * Android Studio: copy the layout xml/android_json_parsing_layout.xml to res/layout/.
 * Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

public class android_json_parsing extends AppCompatActivity {
    static final String JSON = "{"
            + "\"college\": \"Central Department of CSIT\","
            + "\"established\": 1998,"
            + "\"address\": {\"city\": \"Kirtipur\", \"district\": \"Kathmandu\"},"
            + "\"students\": ["
            + "  {\"roll\": 1, \"name\": \"Asha\", \"marks\": [78, 85, 91], \"hostel\": true},"
            + "  {\"roll\": 2, \"name\": \"Bikash\", \"marks\": [65, 72, 70]},"
            + "  {\"roll\": 3, \"name\": \"Chandra\", \"marks\": [88, 94, 90], \"hostel\": false}"
            + "]}";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_json_parsing_layout);
        TextView out = findViewById(R.id.tv_json_output);
        try {
            out.setText(parse(JSON));
        } catch (JSONException e) {
            out.setText("Invalid JSON: " + e.getMessage());
        }
    }

    static String parse(String text) throws JSONException {
        StringBuilder sb = new StringBuilder();
        JSONObject root = new JSONObject(text);
        sb.append(root.getString("college")).append(" (est. ").append(root.getInt("established")).append(")\n");
        JSONObject address = root.getJSONObject("address");                 // nested object
        sb.append(address.getString("city")).append(", ").append(address.getString("district")).append("\n\n");

        JSONArray students = root.getJSONArray("students");                  // array of objects
        JSONArray summary = new JSONArray();
        for (int i = 0; i < students.length(); i++) {
            JSONObject s = students.getJSONObject(i);
            JSONArray marks = s.getJSONArray("marks");
            int total = 0;
            for (int j = 0; j < marks.length(); j++) total += marks.getInt(j);
            boolean hostel = s.optBoolean("hostel", false);                  // missing key -> default
            sb.append(s.getInt("roll")).append(". ").append(s.getString("name"))
              .append(" total=").append(total).append(" hostel=").append(hostel).append('\n');

            JSONObject item = new JSONObject();                              // build JSON
            item.put("name", s.getString("name"));
            item.put("average", Math.round(total * 100.0 / marks.length()) / 100.0);
            summary.put(item);
        }
        sb.append("\nGenerated JSON:\n").append(summary.toString(2));
        return sb.toString();
    }
}
