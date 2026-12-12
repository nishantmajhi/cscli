// Course: CSC479 Game Technology
// Lab (Unity) / Unit 2: Effective Interface Design - pause menu
// Esc toggles a pause panel; Time.timeScale = 0 stops physics, animation and
// scaled timers while UI keeps working. Buttons are wired in code with
// onClick.AddListener (or in the Inspector). Restores the cursor for menus.
// Unity: save as PauseMenu.cs on the Canvas; assign the panel and its three Buttons.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

public class PauseMenu : MonoBehaviour
{
    [SerializeField] private GameObject pausePanel;
    [SerializeField] private Button resumeButton;
    [SerializeField] private Button restartButton;
    [SerializeField] private Button menuButton;
    [SerializeField] private string menuSceneName = "MainMenu";

    public static bool IsPaused { get; private set; }

    void Start()
    {
        pausePanel.SetActive(false);
        resumeButton.onClick.AddListener(Resume);
        restartButton.onClick.AddListener(() => { Resume(); SceneManager.LoadScene(SceneManager.GetActiveScene().name); });
        menuButton.onClick.AddListener(() => { Resume(); SceneManager.LoadScene(menuSceneName); });
    }

    void Update()
    {
        if (Input.GetKeyDown(KeyCode.Escape))
        {
            if (IsPaused) Resume(); else Pause();
        }
    }

    public void Pause()
    {
        IsPaused = true;
        pausePanel.SetActive(true);
        Time.timeScale = 0f;                       // Update still runs; deltaTime becomes 0
        AudioListener.pause = true;
        Cursor.lockState = CursorLockMode.None;
        Cursor.visible = true;
    }

    public void Resume()
    {
        IsPaused = false;
        pausePanel.SetActive(false);
        Time.timeScale = 1f;
        AudioListener.pause = false;
    }

    void OnDestroy() => Time.timeScale = 1f;       // never leave the next scene frozen
}
