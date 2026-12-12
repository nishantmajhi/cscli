// Course: CSC479 Game Technology
// Lab (Unity) / Unit 2: Digital Prototyping - selecting viewpoints: a smooth follow camera
// Follows a target with an offset using Vector3.SmoothDamp in LateUpdate (after
// the target has moved this frame, so there is no jitter), optionally looks at
// it, and clamps the camera inside level bounds (useful for 2D side-scrollers).
// Unity: save as CameraFollow.cs, attach to the Main Camera, drag the player into Target.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API). (Cinemachine does this without code.)
using UnityEngine;

public class CameraFollow : MonoBehaviour
{
    [SerializeField] private Transform target;
    [SerializeField] private Vector3 offset = new Vector3(0f, 5f, -8f);   // third-person: behind and above
    [SerializeField] private float smoothTime = 0.25f;                     // lower = tighter follow
    [SerializeField] private bool lookAtTarget = true;

    [Header("Optional bounds (2D levels)")]
    [SerializeField] private bool useBounds = false;
    [SerializeField] private Vector2 minXY = new Vector2(-20f, -5f);
    [SerializeField] private Vector2 maxXY = new Vector2(20f, 10f);

    private Vector3 velocity = Vector3.zero;                               // used internally by SmoothDamp

    void LateUpdate()
    {
        if (target == null) return;

        Vector3 desired = target.position + offset;
        Vector3 smoothed = Vector3.SmoothDamp(transform.position, desired, ref velocity, smoothTime);

        if (useBounds)
        {
            smoothed.x = Mathf.Clamp(smoothed.x, minXY.x, maxXY.x);
            smoothed.y = Mathf.Clamp(smoothed.y, minXY.y, maxXY.y);
        }
        transform.position = smoothed;

        if (lookAtTarget) transform.LookAt(target.position + Vector3.up);   // aim slightly above the feet

        // simpler alternative: transform.position = Vector3.Lerp(transform.position, desired, 5f * Time.deltaTime);
    }
}
