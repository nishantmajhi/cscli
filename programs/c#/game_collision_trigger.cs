// Course: CSC479 Game Technology
// Lab (Unity) - collision and trigger detection
// OnCollisionEnter/Stay/Exit fire for solid colliders (at least one with a
// Rigidbody); OnTriggerEnter/Exit fire when a collider marked "Is Trigger" is
// entered. Uses tags to tell objects apart and reads contact points and impact
// speed. The 2D physics versions have the same names with "2D".
// Unity: save as CollisionReporter.cs on the player (Rigidbody + Collider); tag objects
// "Enemy", "Hazard", "Checkpoint". Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class CollisionReporter : MonoBehaviour
{
    [SerializeField] private float hardHitSpeed = 8f;
    private Vector3 respawnPoint;

    void Start() => respawnPoint = transform.position;

    // ---------- solid collisions ----------
    void OnCollisionEnter(Collision collision)
    {
        float impact = collision.relativeVelocity.magnitude;
        ContactPoint contact = collision.GetContact(0);
        Debug.Log($"Hit {collision.gameObject.name} at {contact.point} speed {impact:F1}");

        if (collision.gameObject.CompareTag("Enemy") && impact > hardHitSpeed)
            Debug.Log("Hard hit on an enemy!");             // e.g. stomp or ram damage
    }

    void OnCollisionStay(Collision collision) { }          // every physics step while touching
    void OnCollisionExit(Collision collision) => Debug.Log("Stopped touching " + collision.gameObject.name);

    // ---------- triggers (no physical push-back) ----------
    void OnTriggerEnter(Collider other)
    {
        if (other.CompareTag("Hazard"))
        {
            Debug.Log("Fell into a hazard - respawn");
            transform.position = respawnPoint;
        }
        else if (other.CompareTag("Checkpoint"))
        {
            respawnPoint = other.transform.position;
            Debug.Log("Checkpoint saved");
        }
    }

    void OnTriggerExit(Collider other) => Debug.Log("Left trigger " + other.name);

    // ---------- 2D equivalents (use these with Rigidbody2D / Collider2D) ----------
    void OnCollisionEnter2D(Collision2D collision) => Debug.Log("2D collision with " + collision.gameObject.name);
    void OnTriggerEnter2D(Collider2D other) => Debug.Log("2D trigger " + other.name);
}
