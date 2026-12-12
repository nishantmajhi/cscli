// Course: CSC479 Game Technology
// Lab (Unity) - audio: background music and sound effects
// One persistent AudioManager with two AudioSources: a looping music source
// (with a fade between tracks) and an SFX source using PlayOneShot so sounds can
// overlap; volumes are saved with PlayerPrefs and randomised pitch avoids repetition.
// Unity: save as AudioManager.cs on an empty object with two AudioSource components
// (assign them), plus your AudioClips. Call AudioManager.Instance.PlaySfx(clip).
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using System.Collections;
using UnityEngine;

public class AudioManager : MonoBehaviour
{
    public static AudioManager Instance { get; private set; }

    [SerializeField] private AudioSource musicSource;
    [SerializeField] private AudioSource sfxSource;
    [SerializeField] private AudioClip menuMusic;

    void Awake()
    {
        if (Instance != null) { Destroy(gameObject); return; }
        Instance = this;
        DontDestroyOnLoad(gameObject);                         // music keeps playing between scenes
        musicSource.loop = true;
        musicSource.volume = PlayerPrefs.GetFloat("MusicVolume", 0.6f);
        sfxSource.volume = PlayerPrefs.GetFloat("SfxVolume", 1f);
    }

    void Start()
    {
        if (menuMusic != null) PlayMusic(menuMusic);
    }

    public void PlaySfx(AudioClip clip, bool randomPitch = true)
    {
        if (clip == null) return;
        sfxSource.pitch = randomPitch ? Random.Range(0.9f, 1.1f) : 1f;
        sfxSource.PlayOneShot(clip);                          // overlapping sounds on one source
    }

    public void PlayMusic(AudioClip clip, float fadeSeconds = 1f)
    {
        if (musicSource.clip == clip) return;
        StartCoroutine(Crossfade(clip, fadeSeconds));
    }

    private IEnumerator Crossfade(AudioClip next, float seconds)
    {
        float target = PlayerPrefs.GetFloat("MusicVolume", 0.6f);
        for (float t = 0; t < seconds; t += Time.unscaledDeltaTime)   // works while paused
        {
            musicSource.volume = Mathf.Lerp(target, 0f, t / seconds);
            yield return null;
        }
        musicSource.clip = next;
        musicSource.Play();
        for (float t = 0; t < seconds; t += Time.unscaledDeltaTime)
        {
            musicSource.volume = Mathf.Lerp(0f, target, t / seconds);
            yield return null;
        }
        musicSource.volume = target;
    }

    // connect to UI Sliders (0..1) in an options menu
    public void SetMusicVolume(float v) { musicSource.volume = v; PlayerPrefs.SetFloat("MusicVolume", v); }
    public void SetSfxVolume(float v) { sfxSource.volume = v; PlayerPrefs.SetFloat("SfxVolume", v); }

    // 3D positional one-off sound (creates a temporary AudioSource at that point)
    public static void PlayAt(AudioClip clip, Vector3 position) => AudioSource.PlayClipAtPoint(clip, position);
}
