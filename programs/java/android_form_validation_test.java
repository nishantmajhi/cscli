/* Course: CSC484 Mobile Application Development
 * Unit 4: Testing mobile applications - a local unit test (JUnit 4, runs on the JVM, no device)
 * Black-box tests of the validation rules in android_form_validation.java: valid and
 * invalid phone numbers and passwords, including boundary cases.
 * Android Studio: save as app/src/test/java/com/example/csit/android_form_validation_test.java,
 * with testImplementation 'junit:junit:4.13.2'; run: ./gradlew test  (or the green arrow).
 */
package com.example.csit;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import org.junit.Test;

public class android_form_validation_test {
    @Test
    public void validPhoneNumbers() {
        assertTrue(android_form_validation.isValidPhone("9841234567"));
        assertTrue(android_form_validation.isValidPhone("9761234567"));
    }

    @Test
    public void invalidPhoneNumbers() {
        assertFalse(android_form_validation.isValidPhone("984123456"));     // 9 digits (boundary)
        assertFalse(android_form_validation.isValidPhone("98412345678"));   // 11 digits (boundary)
        assertFalse(android_form_validation.isValidPhone("9641234567"));    // wrong prefix
        assertFalse(android_form_validation.isValidPhone("98412abc67"));    // letters
    }

    @Test
    public void strongPasswords() {
        assertTrue(android_form_validation.isStrongPassword("Csit2079"));    // exactly 8 characters
        assertTrue(android_form_validation.isStrongPassword("MobileApp123"));
    }

    @Test
    public void weakPasswords() {
        assertFalse(android_form_validation.isStrongPassword("Csit207"));    // 7 characters
        assertFalse(android_form_validation.isStrongPassword("csit2079"));   // no upper case
        assertFalse(android_form_validation.isStrongPassword("CSIT2079"));   // no lower case
        assertFalse(android_form_validation.isStrongPassword("CsitCsit"));   // no digit
    }
}
