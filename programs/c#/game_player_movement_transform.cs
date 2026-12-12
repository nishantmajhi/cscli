// Course: CSC479 Game Technology
// Lab (Unity) / Unit 2: Digital Prototyping - designing control schemes: moving with the Transform
// Moves and turns an object directly through its Transform using the Input
// Manager axes (WASD/arrows), scaled by Time.deltaTime so speed is the same at
// any frame rate, and keeps it inside the level boundaries. No physics involved.
// Unity: save as PlayerMovementTransform.cs (class name = file name), attach to the player object.
// Needs UnityEngine (Unity 2020 LTS or newer); not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class PlayerMovementTransform : MonoBehaviour
{
    [SerializeField] private float moveSpeed = 5f;        // units per second (editable in the Inspector)
    [SerializeField] private float turnSpeed = 180f;      // degrees per second
    [SerializeField] private Vector2 boundsX = new Vector2(-10f, 10f);
    [SerializeField] private Vector2 boundsZ = new Vector2(-10f, 10f);

    void Update()                                          // once per rendered frame
    {
        float forward = Input.GetAxis("Vertical");         // W/S or Up/Down: -1..1 (smoothed)
        float turn = Input.GetAxis("Horizontal");          // A/D or Left/Right

        // rotate around the Y axis, then move along the object's own forward direction
        transform.Rotate(0f, turn * turnSpeed * Time.deltaTime, 0f);
        transform.Translate(Vector3.forward * forward * moveSpeed * Time.deltaTime, Space.Self);

        // strafing alternative in world space:
        // transform.position += new Vector3(turn, 0, forward).normalized * moveSpeed * Time.deltaTime;

        // keep the player inside the playable area (a formal "boundary")
        Vector3 p = transform.position;
        p.x = Mathf.Clamp(p.x, boundsX.x, boundsX.y);
        p.z = Mathf.Clamp(p.z, boundsZ.x, boundsZ.y);
        transform.position = p;

        if (Input.GetKeyDown(KeyCode.R))                   // reset
        {
            transform.SetPositionAndRotation(Vector3.zero, Quaternion.identity);
        }
    }
}
