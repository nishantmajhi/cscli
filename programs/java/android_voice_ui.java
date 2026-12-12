/* Course: CSC484 Mobile Application Development
 * Unit 3: User interfaces - VUIs and mobile apps: text to speech (speech synthesis) with
 * TextToSpeech (language, pitch, rate), and voice recognition (speech to text) with the
 * RecognizerIntent of the system speech recogniser; recognised text is spoken back.
 * Layout: xml/android_voice_ui_layout.xml -> res/layout/. The device needs a TTS engine
 * and a speech recogniser (Google app). Android 11+: add the RecognitionService <queries>
 * entry from xml/android_manifest.xml. AppCompat; minSdk 24.
 */
package com.example.csit;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.speech.RecognizerIntent;
import android.speech.tts.TextToSpeech;
import android.widget.EditText;
import android.widget.SeekBar;
import android.widget.TextView;
import android.widget.Toast;
import androidx.activity.result.ActivityResultLauncher;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.appcompat.app.AppCompatActivity;
import java.util.ArrayList;
import java.util.Locale;

public class android_voice_ui extends AppCompatActivity {
    private TextToSpeech tts;
    private boolean ttsReady = false;
    private EditText text;
    private TextView heard;

    private final ActivityResultLauncher<Intent> recognizer = registerForActivityResult(
            new ActivityResultContracts.StartActivityForResult(), result -> {
                if (result.getResultCode() == Activity.RESULT_OK && result.getData() != null) {
                    ArrayList<String> matches = result.getData().getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS);
                    if (matches != null && !matches.isEmpty()) {
                        heard.setText("Heard: " + matches.get(0) + "\nAlternatives: " + matches);
                        speak("You said " + matches.get(0));
                    }
                }
            });

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.android_voice_ui_layout);
        text = findViewById(R.id.et_tts_text);
        heard = findViewById(R.id.tv_heard);
        SeekBar rate = findViewById(R.id.sb_tts_rate);

        tts = new TextToSpeech(this, status -> {                     // engine initialises asynchronously
            if (status == TextToSpeech.SUCCESS) {
                int r = tts.setLanguage(Locale.US);
                ttsReady = r != TextToSpeech.LANG_MISSING_DATA && r != TextToSpeech.LANG_NOT_SUPPORTED;
            }
        });

        findViewById(R.id.btn_speak).setOnClickListener(v -> {
            tts.setSpeechRate(0.5f + rate.getProgress() / 10f);       // 0.5x .. 1.5x
            tts.setPitch(1.0f);
            speak(text.getText().toString());
        });

        findViewById(R.id.btn_listen).setOnClickListener(v -> {
            Intent intent = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
            intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
            intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, Locale.getDefault().toLanguageTag());
            intent.putExtra(RecognizerIntent.EXTRA_PROMPT, "Say something");
            intent.putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 3);
            try {
                recognizer.launch(intent);
            } catch (android.content.ActivityNotFoundException e) {
                Toast.makeText(this, "No speech recogniser on this device", Toast.LENGTH_SHORT).show();
            }
        });
    }

    private void speak(String s) {
        if (!ttsReady) {
            Toast.makeText(this, "Text-to-speech not ready", Toast.LENGTH_SHORT).show();
            return;
        }
        tts.speak(s, TextToSpeech.QUEUE_FLUSH, null, "utterance-" + System.currentTimeMillis());
    }

    @Override
    protected void onDestroy() {
        tts.stop();
        tts.shutdown();                                               // release the engine
        super.onDestroy();
    }
}
