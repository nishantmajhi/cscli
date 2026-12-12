// Course: CSC479 Game Technology
// Lab (Unity) - save games as JSON files with JsonUtility
// A [Serializable] SaveData class (position, health, inventory, level) is
// turned into JSON with JsonUtility and written to Application.persistentDataPath,
// the per-user folder that works on every platform; loading reverses it.
// Unity: save as SaveSystem.cs on the player; F5 saves, F9 loads. Needs Health.cs.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;
using UnityEngine.SceneManagement;

[Serializable]
public class SaveData                                    // public fields: what JsonUtility serialises
{
    public string sceneName;
    public Vector3 position;
    public int health;
    public int score;
    public List<string> inventory = new List<string>();
    public string savedAt;
}

public class SaveSystem : MonoBehaviour
{
    [SerializeField] private List<string> inventory = new List<string> { "sword" };
    private string SavePath => Path.Combine(Application.persistentDataPath, "save1.json");

    void Update()
    {
        if (Input.GetKeyDown(KeyCode.F5)) Save();
        if (Input.GetKeyDown(KeyCode.F9)) Load();
    }

    public void Save()
    {
        var data = new SaveData
        {
            sceneName = SceneManager.GetActiveScene().name,
            position = transform.position,
            health = GetComponent<Health>() != null ? GetComponent<Health>().Current : 100,
            score = GameManager.Instance != null ? GameManager.Instance.Score : 0,
            inventory = new List<string>(inventory),
            savedAt = DateTime.Now.ToString("yyyy-MM-dd HH:mm")
        };
        string json = JsonUtility.ToJson(data, prettyPrint: true);
        File.WriteAllText(SavePath, json);
        Debug.Log($"Saved to {SavePath}\n{json}");
    }

    public void Load()
    {
        if (!File.Exists(SavePath)) { Debug.Log("No save file yet"); return; }
        try
        {
            SaveData data = JsonUtility.FromJson<SaveData>(File.ReadAllText(SavePath));
            // (a full game would load data.sceneName first, then apply the rest after it loads)
            var cc = GetComponent<CharacterController>();
            if (cc != null) cc.enabled = false;          // a CharacterController overrides position changes
            transform.position = data.position;
            if (cc != null) cc.enabled = true;
            inventory = data.inventory;
            Debug.Log($"Loaded save from {data.savedAt}: health {data.health}, score {data.score}, items {string.Join(",", inventory)}");
        }
        catch (Exception e)                              // corrupt or edited file
        {
            Debug.LogWarning("Could not load save: " + e.Message);
        }
    }
}
