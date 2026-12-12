// Course: CSC479 Game Technology
// Lab (Unity) - raycasting: hitscan shooting and line of sight
// Casts a ray from the centre of the camera (or the mouse position) with
// Physics.Raycast, limited by distance and a LayerMask, damages a Health
// component on the hit object, pushes rigidbodies, spawns an impact effect and
// draws the ray in the Scene view. Also a RaycastAll example.
// Unity: save as RaycastShooter.cs on the Main Camera; assign Hit Mask (e.g. Default, Enemy)
// and an optional impact prefab. Uses Health.cs (game_health_system.cs).
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class RaycastShooter : MonoBehaviour
{
    [SerializeField] private float range = 100f;
    [SerializeField] private int damage = 25;
    [SerializeField] private float pushForce = 5f;
    [SerializeField] private LayerMask hitMask = ~0;          // everything by default
    [SerializeField] private GameObject impactEffectPrefab;
    [SerializeField] private bool aimWithMouse = false;

    private Camera cam;

    void Awake() => cam = GetComponent<Camera>();

    void Update()
    {
        if (!Input.GetButtonDown("Fire1")) return;

        Ray ray = aimWithMouse
            ? cam.ScreenPointToRay(Input.mousePosition)              // from the cursor
            : cam.ViewportPointToRay(new Vector3(0.5f, 0.5f, 0f));   // from the crosshair

        if (Physics.Raycast(ray, out RaycastHit hit, range, hitMask, QueryTriggerInteraction.Ignore))
        {
            Debug.DrawLine(ray.origin, hit.point, Color.red, 1f);
            Debug.Log($"Hit {hit.collider.name} at {hit.distance:F1} m");

            Health health = hit.collider.GetComponentInParent<Health>();
            if (health != null) health.TakeDamage(damage);

            if (hit.rigidbody != null) hit.rigidbody.AddForceAtPosition(ray.direction * pushForce, hit.point, ForceMode.Impulse);

            if (impactEffectPrefab != null)                           // face the effect away from the surface
            {
                GameObject fx = Instantiate(impactEffectPrefab, hit.point, Quaternion.LookRotation(hit.normal));
                Destroy(fx, 2f);
            }
        }
        else
        {
            Debug.DrawRay(ray.origin, ray.direction * range, Color.yellow, 1f);
        }

        // everything along the ray (e.g. a piercing shot), sorted by distance
        RaycastHit[] all = Physics.RaycastAll(ray, range, hitMask);
        System.Array.Sort(all, (a, b) => a.distance.CompareTo(b.distance));
        foreach (RaycastHit h in all) Debug.Log("  along the ray: " + h.collider.name);
    }

    // line of sight test that enemies can use: is anything between me and the target?
    public static bool CanSee(Vector3 eye, Transform target, LayerMask obstacles)
    {
        Vector3 toTarget = target.position - eye;
        return !Physics.Raycast(eye, toTarget.normalized, toTarget.magnitude, obstacles);
    }
}
