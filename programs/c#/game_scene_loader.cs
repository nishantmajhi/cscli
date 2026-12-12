// Course: CSC479 Game Technology
// Lab (Unity) - scene management: menus, levels and loading screens
// Loads scenes by name or build index, reloads the current level, goes to the
// next level, loads asynchronously while a progress bar fills, and keeps one
// object alive across scenes with DontDestroyOnLoad.
// Unity: save as SceneLoader.cs on an object whose child is the loading-screen Canvas (so both
// survive scene changes); add every scene to File > Build Settings; hook the public methods
// to UI Buttons. Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using System.Collections;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

public class SceneLoader : MonoBehaviour
{
    [SerializeField] private GameObject loadingScreen;     // panel with the progress bar
    [SerializeField] private Slider progressBar;

    private static SceneLoader instance;

    void Awake()
    {
        if (instance != null) { Destroy(gameObject); return; }
        instance = this;
        DontDestroyOnLoad(gameObject);                    // survives LoadScene, with its child Canvas
        SceneManager.sceneLoaded += (scene, mode) => Debug.Log("Loaded scene " + scene.name);
    }

    public void LoadByName(string sceneName) => SceneManager.LoadScene(sceneName);   // e.g. "MainMenu"

    public void ReloadCurrent() => SceneManager.LoadScene(SceneManager.GetActiveScene().buildIndex);

    public void LoadNextLevel()
    {
        int next = SceneManager.GetActiveScene().buildIndex + 1;
        if (next >= SceneManager.sceneCountInBuildSettings) next = 0;   // back to the menu after the last level
        StartCoroutine(LoadAsync(next));
    }

    private IEnumerator LoadAsync(int buildIndex)
    {
        loadingScreen.SetActive(true);
        AsyncOperation op = SceneManager.LoadSceneAsync(buildIndex);
        op.allowSceneActivation = false;                  // wait until we are ready to switch
        while (op.progress < 0.9f)                        // progress stops at 0.9 until activation
        {
            progressBar.value = op.progress / 0.9f;
            yield return null;                            // next frame
        }
        progressBar.value = 1f;
        yield return new WaitForSeconds(0.3f);
        op.allowSceneActivation = true;
        yield return new WaitUntil(() => op.isDone);
        loadingScreen.SetActive(false);
    }

    public void QuitGame()
    {
        Debug.Log("Quit");
        Application.Quit();                               // ignored in the Editor
    }
}
