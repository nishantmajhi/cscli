// Course: CSC479 Game Technology
// Lab (Unity) - timers and coroutines
// A level countdown shown on screen (Update + Time.deltaTime), plus coroutines:
// a "3, 2, 1, GO!" start sequence with WaitForSeconds, a blinking warning,
// WaitUntil, WaitForSecondsRealtime (works while the game is paused) and
// StopCoroutine. A coroutine pauses at each yield and resumes on a later frame.
// Unity: save as LevelTimer.cs; assign a TextMeshPro text. Needs UnityEngine/TMPro;
// not compiled with Unity here (type-checked against a stand-in API).
using System.Collections;
using TMPro;
using UnityEngine;

public class LevelTimer : MonoBehaviour
{
    [SerializeField] private float levelSeconds = 60f;
    [SerializeField] private TextMeshProUGUI label;

    private float remaining;
    private bool running;
    private Coroutine blink;

    void Start()
    {
        remaining = levelSeconds;
        StartCoroutine(StartSequence());
    }

    private IEnumerator StartSequence()
    {
        for (int i = 3; i > 0; i--)
        {
            label.text = i.ToString();
            yield return new WaitForSeconds(1f);          // scaled time
        }
        label.text = "GO!";
        yield return new WaitForSecondsRealtime(0.5f);    // ignores Time.timeScale
        running = true;
        yield return new WaitUntil(() => remaining <= 10f);
        blink = StartCoroutine(BlinkWarning());           // last ten seconds
    }

    private IEnumerator BlinkWarning()
    {
        while (true)
        {
            label.color = label.color == Color.red ? Color.white : Color.red;
            yield return new WaitForSeconds(0.25f);
        }
    }

    void Update()
    {
        if (!running) return;
        remaining -= Time.deltaTime;
        if (remaining <= 0f)
        {
            remaining = 0f;
            running = false;
            if (blink != null) StopCoroutine(blink);
            label.color = Color.white;
            label.text = "TIME UP";
            if (GameManager.Instance != null) GameManager.Instance.LoseLife();
            return;
        }
        int minutes = (int)(remaining / 60f), seconds = (int)(remaining % 60f);
        label.text = $"{minutes:00}:{seconds:00}";
    }

    public void AddTime(float seconds) => remaining += seconds;    // e.g. from a pickup
}
