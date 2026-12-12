// Course: CSC479 Game Technology
// Lab (Unity) / Unit 2: Digital Prototyping - selecting viewpoints and control schemes: first person
// Mouse look (yaw turns the body, pitch tilts the camera, clamped to +-80
// degrees) and WASD movement with a CharacterController, gravity and jumping.
// The cursor is locked to the window; Esc frees it.
// Unity: save as FirstPersonController.cs on a Capsule with a CharacterController; make the
// Main Camera a child at eye height and assign it to Camera Pivot.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class FirstPersonController : MonoBehaviour
{
    [SerializeField] private Transform cameraPivot;
    [SerializeField] private float mouseSensitivity = 2f;
    [SerializeField] private float walkSpeed = 4f;
    [SerializeField] private float sprintSpeed = 7f;
    [SerializeField] private float jumpHeight = 1.2f;
    [SerializeField] private float gravity = -20f;
    [SerializeField] private bool invertY = false;          // an accessibility / preference option

    private CharacterController controller;
    private float pitch;
    private float verticalVelocity;

    void Start()
    {
        controller = GetComponent<CharacterController>();
        Cursor.lockState = CursorLockMode.Locked;
        Cursor.visible = false;
    }

    void Update()
    {
        // ----- look -----
        float mouseX = Input.GetAxis("Mouse X") * mouseSensitivity;
        float mouseY = Input.GetAxis("Mouse Y") * mouseSensitivity * (invertY ? 1f : -1f);
        transform.Rotate(Vector3.up * mouseX);                     // yaw: whole body
        pitch = Mathf.Clamp(pitch + mouseY, -80f, 80f);            // pitch: camera only
        cameraPivot.localRotation = Quaternion.Euler(pitch, 0f, 0f);

        // ----- move -----
        Vector3 move = transform.right * Input.GetAxis("Horizontal") + transform.forward * Input.GetAxis("Vertical");
        float speed = Input.GetKey(KeyCode.LeftShift) ? sprintSpeed : walkSpeed;
        move = Vector3.ClampMagnitude(move, 1f) * speed;

        // ----- gravity and jump (v = sqrt(2 g h)) -----
        if (controller.isGrounded && verticalVelocity < 0f) verticalVelocity = -2f;   // keep it pressed to the ground
        if (controller.isGrounded && Input.GetButtonDown("Jump"))
            verticalVelocity = Mathf.Sqrt(jumpHeight * -2f * gravity);
        verticalVelocity += gravity * Time.deltaTime;
        move.y = verticalVelocity;

        controller.Move(move * Time.deltaTime);                     // collides and slides along walls

        if (Input.GetKeyDown(KeyCode.Escape))
        {
            Cursor.lockState = CursorLockMode.None;
            Cursor.visible = true;
        }
    }
}
