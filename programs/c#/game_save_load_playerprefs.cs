// Course: CSC479 Game Technology
// Lab (Unity) - saving and loading small data with PlayerPrefs
// PlayerPrefs stores int, float and string values by key (registry on
// Windows, plist on macOS, files on other platforms): ideal for high scores,
// settings and the last unlocked level, not for large or secret data.
// Unity: save as SaveSettings.cs on any object; press F5 to save, F9 to load, Delete to reset.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class SaveSettings : MonoBehaviour
{
    private const string HighScoreKey = "HighScore";
    private const string LevelKey = "UnlockedLevel";
    private const string NameKey = "PlayerName";
    private const string VolumeKey = "MasterVolume";

    public int highScore;
    public int unlockedLevel = 1;
    public string playerName = "Player";
    [Range(0f, 1f)] public float masterVolume = 0.8f;

    void Start() => Load();

    void Update()
    {
        if (Input.GetKeyDown(KeyCode.F5)) Save();
        if (Input.GetKeyDown(KeyCode.F9)) Load();
        if (Input.GetKeyDown(KeyCode.Delete)) ResetAll();
    }

    public void Save()
    {
        PlayerPrefs.SetInt(HighScoreKey, highScore);
        PlayerPrefs.SetInt(LevelKey, unlockedLevel);
        PlayerPrefs.SetString(NameKey, playerName);
        PlayerPrefs.SetFloat(VolumeKey, masterVolume);
        PlayerPrefs.Save();                             // write to disk now (also happens on quit)
        Debug.Log("Saved");
    }

    public void Load()
    {
        highScore = PlayerPrefs.GetInt(HighScoreKey, 0);          // second argument = default
        unlockedLevel = PlayerPrefs.GetInt(LevelKey, 1);
        playerName = PlayerPrefs.GetString(NameKey, "Player");
        masterVolume = PlayerPrefs.GetFloat(VolumeKey, 0.8f);
        AudioListener.volume = masterVolume;
        Debug.Log($"Loaded: {playerName}, best {highScore}, level {unlockedLevel}, volume {masterVolume:F1}");
    }

    public void SubmitScore(int score)
    {
        if (score <= highScore) return;
        highScore = score;
        Save();
    }

    public void ResetAll()
    {
        if (PlayerPrefs.HasKey(HighScoreKey)) PlayerPrefs.DeleteKey(HighScoreKey);
        PlayerPrefs.DeleteAll();                        // everything this game stored
        Load();
    }
}
