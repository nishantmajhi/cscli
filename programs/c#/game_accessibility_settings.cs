// Course: CSC479 Game Technology
// Unit 2: Fun and Accessibility - is your game accessible?
// Common accessibility options in one settings component: subtitles on/off,
// UI text scale, a colour-blind-friendly palette (no meaning carried by red/green
// alone), hold-to-toggle input, reduced camera shake, game speed (difficulty
// assist) and a remappable jump key, all saved with PlayerPrefs.
// Unity: save as AccessibilitySettings.cs on a persistent object; connect UI Toggles/Sliders
// to the public setters. Needs UnityEngine and TextMeshPro; not compiled with Unity here (type-checked against a stand-in API).
using TMPro;
using UnityEngine;

public class AccessibilitySettings : MonoBehaviour
{
    public static AccessibilitySettings Instance { get; private set; }

    [SerializeField] private TextMeshProUGUI subtitleText;
    [SerializeField] private TextMeshProUGUI[] scalableTexts;

    public bool Subtitles { get; private set; }
    public float TextScale { get; private set; }
    public bool ColorBlindPalette { get; private set; }
    public bool ToggleInsteadOfHold { get; private set; }
    public float ShakeStrength { get; private set; }
    public float GameSpeed { get; private set; }
    public KeyCode JumpKey { get; private set; }

    private float[] baseSizes;
    private bool waitingForKey;

    void Awake()
    {
        Instance = this;
        baseSizes = new float[scalableTexts.Length];
        for (int i = 0; i < scalableTexts.Length; i++) baseSizes[i] = scalableTexts[i].fontSize;

        Subtitles = PlayerPrefs.GetInt("acc_subtitles", 1) == 1;           // on by default
        ColorBlindPalette = PlayerPrefs.GetInt("acc_cb", 0) == 1;
        ToggleInsteadOfHold = PlayerPrefs.GetInt("acc_toggle", 0) == 1;
        ShakeStrength = PlayerPrefs.GetFloat("acc_shake", 1f);
        JumpKey = (KeyCode)PlayerPrefs.GetInt("acc_jump", (int)KeyCode.Space);
        SetTextScale(PlayerPrefs.GetFloat("acc_textscale", 1f));
        SetGameSpeed(PlayerPrefs.GetFloat("acc_speed", 1f));
    }

    // ---- setters for UI controls ----
    public void SetSubtitles(bool on) { Subtitles = on; PlayerPrefs.SetInt("acc_subtitles", on ? 1 : 0); }
    public void SetColorBlind(bool on) { ColorBlindPalette = on; PlayerPrefs.SetInt("acc_cb", on ? 1 : 0); }
    public void SetToggleMode(bool on) { ToggleInsteadOfHold = on; PlayerPrefs.SetInt("acc_toggle", on ? 1 : 0); }
    public void SetShake(float s) { ShakeStrength = Mathf.Clamp01(s); PlayerPrefs.SetFloat("acc_shake", ShakeStrength); }

    public void SetTextScale(float scale)
    {
        TextScale = Mathf.Clamp(scale, 0.8f, 2f);
        for (int i = 0; i < scalableTexts.Length; i++) scalableTexts[i].fontSize = baseSizes[i] * TextScale;
        PlayerPrefs.SetFloat("acc_textscale", TextScale);
    }

    public void SetGameSpeed(float speed)                 // 0.5 = everything at half speed
    {
        GameSpeed = Mathf.Clamp(speed, 0.5f, 1f);
        Time.timeScale = GameSpeed;
        PlayerPrefs.SetFloat("acc_speed", GameSpeed);
    }

    // ---- helpers other scripts use ----
    public void ShowSubtitle(string speaker, string line)
    {
        if (!Subtitles || subtitleText == null) return;
        subtitleText.text = $"<b>{speaker}:</b> {line}";       // name the speaker
    }

    // blue/orange are distinguishable for the common red-green colour blindness
    public Color GoodColor => ColorBlindPalette ? new Color(0.0f, 0.45f, 0.70f) : Color.green;
    public Color BadColor => ColorBlindPalette ? new Color(0.90f, 0.60f, 0.0f) : Color.red;

    private bool aimToggled;
    public bool IsAiming(KeyCode key)                     // hold-to-aim or press-to-toggle
    {
        if (!ToggleInsteadOfHold) return Input.GetKey(key);
        if (Input.GetKeyDown(key)) aimToggled = !aimToggled;
        return aimToggled;
    }

    // remapping: call StartRebind() from a button, then press any key
    public void StartRebind() => waitingForKey = true;

    void Update()
    {
        if (!waitingForKey || !Input.anyKeyDown) return;
        foreach (KeyCode k in System.Enum.GetValues(typeof(KeyCode)))
        {
            if (k == KeyCode.Escape || !Input.GetKeyDown(k)) continue;
            JumpKey = k;
            PlayerPrefs.SetInt("acc_jump", (int)k);
            waitingForKey = false;
            Debug.Log("Jump is now " + k);
            break;
        }
    }
}
