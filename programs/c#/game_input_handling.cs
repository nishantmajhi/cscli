// Course: CSC479 Game Technology
// Lab (Unity) / Unit 2: Digital Prototyping - designing control schemes: reading input
// The classic Input Manager API: keys (GetKey / GetKeyDown / GetKeyUp), virtual
// buttons and axes (raw vs smoothed), mouse position, buttons and scroll wheel,
// converting the mouse to world space, and touches on mobile.
// Unity: save as InputDemo.cs on any object; watch the Console. Project Settings > Player >
// Active Input Handling must include "Input Manager (Old)". The new Input System is shown below.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class InputDemo : MonoBehaviour
{
    void Update()
    {
        // ----- keyboard -----
        if (Input.GetKeyDown(KeyCode.Space)) Debug.Log("Space pressed this frame");
        if (Input.GetKey(KeyCode.LeftShift)) Debug.Log("Shift is held");
        if (Input.GetKeyUp(KeyCode.E)) Debug.Log("E released");

        // ----- virtual buttons/axes (Edit > Project Settings > Input Manager); remappable, work with gamepads -----
        if (Input.GetButtonDown("Fire1")) Debug.Log("Fire1 (left mouse / left ctrl / gamepad button)");
        float smooth = Input.GetAxis("Horizontal");      // eases toward -1..1
        float raw = Input.GetAxisRaw("Horizontal");      // jumps straight to -1, 0 or 1
        if (raw != 0f) Debug.Log($"Horizontal raw {raw}, smoothed {smooth:F2}");

        // ----- mouse -----
        if (Input.GetMouseButtonDown(0))
        {
            Vector3 screen = Input.mousePosition;                       // pixels, (0,0) bottom-left
            Vector3 world = Camera.main.ScreenToWorldPoint(new Vector3(screen.x, screen.y, 10f));
            Debug.Log($"Click at screen {screen} -> world {world}");
        }
        float scroll = Input.mouseScrollDelta.y;
        if (scroll != 0f) Debug.Log("Scroll " + scroll);

        // ----- touch (phones/tablets) -----
        for (int i = 0; i < Input.touchCount; i++)
        {
            Touch t = Input.GetTouch(i);
            if (t.phase == TouchPhase.Began) Debug.Log($"Finger {t.fingerId} down at {t.position}");
        }

        // ----- any key -----
        if (Input.anyKeyDown && Input.inputString.Length > 0) Debug.Log("Typed: " + Input.inputString);
    }
}

/* New Input System (package com.unity.inputsystem), same idea with actions:
   using UnityEngine.InputSystem;
   public class NewInputDemo : MonoBehaviour
   {
       [SerializeField] InputActionReference move, jump;      // from an .inputactions asset
       void OnEnable()  { move.action.Enable(); jump.action.Enable(); jump.action.performed += OnJump; }
       void OnDisable() { jump.action.performed -= OnJump; }
       void OnJump(InputAction.CallbackContext ctx) => Debug.Log("Jump");
       void Update() { Vector2 m = move.action.ReadValue<Vector2>(); }
       // direct device access: Keyboard.current.spaceKey.wasPressedThisFrame, Mouse.current.position.ReadValue()
   }
*/
