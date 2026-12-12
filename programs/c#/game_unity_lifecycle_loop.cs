// Course: CSC479 Game Technology
// Lab (Unity) - the Unity game loop and MonoBehaviour event functions
// Logs every main event function in the order Unity calls them:
//   Awake -> OnEnable -> Start -> (FixedUpdate x n -> Update -> LateUpdate -> render) per frame
//   -> OnApplicationPause/Focus -> OnDisable -> OnDestroy -> OnApplicationQuit
// FixedUpdate runs at a fixed rate (physics, Time.fixedDeltaTime = 0.02 s) and may run
// 0, 1 or several times per frame; Update runs once per frame (input, game logic).
// Unity: save as LifecycleLogger.cs on any object; press Play, watch the Console, then disable
// the object or stop Play. Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class LifecycleLogger : MonoBehaviour
{
    [SerializeField] private int framesToLog = 3;        // avoid flooding the Console
    private int frame;
    private int fixedStepsThisFrame;

    void Awake() => Debug.Log("Awake: object created, references between components can be set up");
    void OnEnable() => Debug.Log("OnEnable: object/component became active (subscribe to events here)");
    void Start() => Debug.Log($"Start: just before the first Update; fixedDeltaTime={Time.fixedDeltaTime}");

    void FixedUpdate()
    {
        fixedStepsThisFrame++;                           // physics step: apply forces here
    }

    void Update()
    {
        if (frame < framesToLog)
            Debug.Log($"Update frame {Time.frameCount}: deltaTime={Time.deltaTime:F4}s after {fixedStepsThisFrame} FixedUpdate(s)");
        fixedStepsThisFrame = 0;
    }

    void LateUpdate()
    {
        if (frame < framesToLog) Debug.Log("LateUpdate: after all Updates (camera follow goes here)");
        frame++;
    }

    void OnBecameVisible() => Debug.Log("OnBecameVisible: a camera can see the renderer");
    void OnApplicationFocus(bool hasFocus) => Debug.Log("OnApplicationFocus " + hasFocus);
    void OnApplicationPause(bool paused) => Debug.Log("OnApplicationPause " + paused);   // mobile: app sent to background
    void OnDisable() => Debug.Log("OnDisable: unsubscribe from events here");
    void OnDestroy() => Debug.Log("OnDestroy: object is being removed");
    void OnApplicationQuit() => Debug.Log("OnApplicationQuit");
}
