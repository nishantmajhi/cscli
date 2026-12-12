// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - selecting viewpoints: first person, third person, top-down, side view
// Press V to cycle the camera through four viewpoints around the same player
// and compare how each changes what the player can see and control. Switches
// between perspective and orthographic projection and blends smoothly.
// Unity: save as CameraViewpoints.cs on the Main Camera; assign the player.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class CameraViewpoints : MonoBehaviour
{
    private enum View { FirstPerson, ThirdPerson, TopDown, SideView }

    [SerializeField] private Transform player;
    [SerializeField] private float blendSpeed = 6f;

    private View view = View.ThirdPerson;
    private Camera cam;

    void Awake() => cam = GetComponent<Camera>();

    void Update()
    {
        if (Input.GetKeyDown(KeyCode.V))
        {
            view = (View)(((int)view + 1) % 4);
            Debug.Log("Viewpoint: " + view);
            cam.orthographic = view == View.SideView;             // flat 2D-style look
            if (cam.orthographic) cam.orthographicSize = 6f;
        }
    }

    void LateUpdate()
    {
        if (player == null) return;
        Vector3 pos; Quaternion rot;
        switch (view)
        {
            case View.FirstPerson:                                // immersive, limited awareness
                pos = player.position + Vector3.up * 1.6f;
                rot = player.rotation;
                break;
            case View.ThirdPerson:                                // see your character and surroundings
                pos = player.position - player.forward * 6f + Vector3.up * 3f;
                rot = Quaternion.LookRotation(player.position + Vector3.up - pos);
                break;
            case View.TopDown:                                    // strategy view, full map awareness
                pos = player.position + Vector3.up * 15f;
                rot = Quaternion.Euler(90f, 0f, 0f);
                break;
            default:                                              // side view: platformer
                pos = player.position + new Vector3(0f, 2f, -12f);
                rot = Quaternion.identity;
                break;
        }
        float k = 1f - Mathf.Exp(-blendSpeed * Time.deltaTime);   // frame-rate independent smoothing
        transform.SetPositionAndRotation(Vector3.Lerp(transform.position, pos, k), Quaternion.Slerp(transform.rotation, rot, k));
    }
}
