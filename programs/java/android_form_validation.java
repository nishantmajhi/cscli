/* Course: CSC484 Mobile Application Development
 * Lab: Create form and form validation - a registration form (EditText, RadioGroup,
 * Spinner, CheckBox) validated on submit with setError() messages; the rules live in a
 * plain static method so they can be unit tested (see android_form_validation_test.java).
 * Android Studio: copy to app/src/main/java/com/example/csit/ and the layout
 * xml/android_form_validation_layout.xml to res/layout/. Needs AndroidX AppCompat; minSdk 24.
 */
package com.example.csit;

import android.os.Bundle;
import android.util.Patterns;
import android.widget.ArrayAdapter;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.RadioButton;
import android.widget.RadioGroup;
import android.widget.Spinner;
import android.widget.TextView;
import androidx.appcompat.app.AppCompatActivity;

public class android_form_validation extends AppCompatActivity {
    private EditText name, email, phone, password, confirm;
    private RadioGroup gender;
    private Spinner semester;
    private CheckBox terms;
    private TextView summary;

    // Pure Java rules (no Android classes), easy to test on the JVM
    static boolean isValidPhone(String s) { return s.matches("9[78]\\d{8}"); }          // Nepali mobile numbers
    static boolean isStrongPassword(String s) {
        return s.length() >= 8 && s.matches(".*[A-Z].*") && s.matches(".*[a-z].*") && s.matches(".*\\d.*");
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_form_validation_layout);
        name = findViewById(R.id.et_name);
        email = findViewById(R.id.et_email);
        phone = findViewById(R.id.et_phone);
        password = findViewById(R.id.et_password);
        confirm = findViewById(R.id.et_confirm);
        gender = findViewById(R.id.rg_gender);
        semester = findViewById(R.id.sp_semester);
        terms = findViewById(R.id.cb_terms);
        summary = findViewById(R.id.tv_summary);

        String[] semesters = {"Select semester", "I", "II", "III", "IV", "V", "VI", "VII", "VIII"};
        semester.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, semesters));

        findViewById(R.id.btn_register).setOnClickListener(v -> {
            if (validate()) {
                RadioButton g = findViewById(gender.getCheckedRadioButtonId());
                summary.setText("Registered: " + name.getText() + ", " + email.getText() + ", "
                        + g.getText() + ", semester " + semester.getSelectedItem());
            } else {
                summary.setText("Please fix the errors above");
            }
        });
    }

    private boolean validate() {
        boolean ok = true;
        if (name.getText().toString().trim().length() < 3) {
            name.setError("Enter at least 3 characters");          // red error icon + message
            ok = false;
        }
        if (!Patterns.EMAIL_ADDRESS.matcher(email.getText().toString().trim()).matches()) {
            email.setError("Enter a valid email address");
            ok = false;
        }
        if (!isValidPhone(phone.getText().toString().trim())) {
            phone.setError("10 digits starting with 97 or 98");
            ok = false;
        }
        if (!isStrongPassword(password.getText().toString())) {
            password.setError("8+ characters with upper case, lower case and a digit");
            ok = false;
        }
        if (!confirm.getText().toString().equals(password.getText().toString())) {
            confirm.setError("Passwords do not match");
            ok = false;
        }
        if (gender.getCheckedRadioButtonId() == -1) {
            summary.setText("Select a gender");
            ok = false;
        }
        if (semester.getSelectedItemPosition() == 0) {
            ok = false;
        }
        if (!terms.isChecked()) {
            terms.setError("You must accept the terms");
            ok = false;
        }
        return ok;
    }
}
