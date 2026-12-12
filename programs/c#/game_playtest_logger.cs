// Course: CSC479 Game Technology
// Unit 2: Playtesting - data gathering during a playtest session (Unity)
// Records start, death, complete and quit events with time and position to a
// CSV file in Application.persistentDataPath, in the format analysed by
// game_playtest_metrics.cs. Combine it with notes from watching the tester.
// Unity: save as PlaytestLogger.cs on an object in each level (it persists); call
// PlaytestLogger.Log("death", transform.position) from the player's death code.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using System.Globalization;
using System.IO;
using UnityEngine;
using UnityEngine.SceneManagement;

public class PlaytestLogger : MonoBehaviour
{
    [SerializeField] private string testerId = "p1";     // set before each session
    private static PlaytestLogger instance;
    private string filePath;
    private float levelStartTime;

    void Awake()
    {
        if (instance != null) { Destroy(gameObject); return; }
        instance = this;
        DontDestroyOnLoad(gameObject);
        filePath = Path.Combine(Application.persistentDataPath, $"playtest_{testerId}.csv");
        SceneManager.sceneLoaded += OnSceneLoaded;
        Debug.Log("Playtest log: " + filePath);
    }

    private void OnSceneLoaded(Scene scene, LoadSceneMode mode)
    {
        levelStartTime = Time.time;
        Log("start", Vector3.zero);
    }

    // tester,level,event,seconds,x-position
    public static void Log(string kind, Vector3 position)
    {
        if (instance == null) return;
        string line = string.Format(CultureInfo.InvariantCulture, "{0},{1},{2},{3:F1},{4}",
            instance.testerId, SceneManager.GetActiveScene().buildIndex, kind,
            Time.time - instance.levelStartTime, Mathf.RoundToInt(position.x));
        File.AppendAllText(instance.filePath, line + "\n");
    }

    void OnApplicationQuit() => Log("quit", Vector3.zero);
    void OnDestroy()
    {
        if (instance == this) SceneManager.sceneLoaded -= OnSceneLoaded;
    }
}
