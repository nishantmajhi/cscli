// Course: CSC479 Game Technology
// Lab (Unity) / Unit 2: Effective Interface Design - score, lives and game-over UI
// A singleton GameManager keeps the game state (score, lives, high score),
// raises C# events when it changes, and updates TextMeshPro labels and a
// game-over panel. Other scripts call GameManager.Instance.AddScore(10).
// Unity: save as GameManager.cs on an empty "GameManager" object; create a Canvas with two
// TextMeshPro texts and a hidden GameOver panel and drag them in (TextMeshPro package, Unity 2020+).
// Needs UnityEngine and TMPro; not compiled with Unity here (type-checked against a stand-in API).
using System;
using TMPro;
using UnityEngine;
using UnityEngine.SceneManagement;

public class GameManager : MonoBehaviour
{
    public static GameManager Instance { get; private set; }

    [SerializeField] private int startLives = 3;
    [SerializeField] private TextMeshProUGUI scoreText;
    [SerializeField] private TextMeshProUGUI livesText;
    [SerializeField] private GameObject gameOverPanel;

    public int Score { get; private set; }
    public int Lives { get; private set; }
    public bool IsGameOver { get; private set; }

    public event Action<int> ScoreChanged;             // other systems (audio, achievements) can listen
    public event Action GameOver;

    void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }   // only one manager
        Instance = this;
    }

    void Start()
    {
        Lives = startLives;
        gameOverPanel.SetActive(false);
        RefreshUI();
    }

    public void AddScore(int amount)
    {
        if (IsGameOver) return;
        Score += amount;
        ScoreChanged?.Invoke(Score);
        RefreshUI();
    }

    public void LoseLife()
    {
        if (IsGameOver) return;
        Lives--;
        RefreshUI();
        if (Lives <= 0) EndGame();
    }

    private void EndGame()
    {
        IsGameOver = true;
        int best = PlayerPrefs.GetInt("HighScore", 0);
        if (Score > best) PlayerPrefs.SetInt("HighScore", Score);
        gameOverPanel.SetActive(true);
        Time.timeScale = 0f;                             // freeze gameplay
        GameOver?.Invoke();
    }

    // hook this to the "Restart" button's OnClick in the Inspector
    public void Restart()
    {
        Time.timeScale = 1f;
        SceneManager.LoadScene(SceneManager.GetActiveScene().buildIndex);
    }

    private void RefreshUI()
    {
        scoreText.text = $"Score: {Score}   Best: {PlayerPrefs.GetInt("HighScore", 0)}";
        livesText.text = $"Lives: {Mathf.Max(Lives, 0)}";
    }
}
