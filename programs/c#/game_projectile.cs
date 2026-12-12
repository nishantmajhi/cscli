// Course: CSC479 Game Technology
// Lab (Unity) - prefabs: a projectile that flies, hits and destroys itself
// The bullet prefab gets its speed once from Rigidbody.velocity, ignores the
// shooter, damages whatever Health it hits, and is destroyed after a lifetime
// so missed shots do not pile up. Fired by game_weapon_fire_rate.cs.
// Unity: save as Projectile.cs on a small sphere prefab with a Rigidbody (Use Gravity off,
// Collision Detection: Continuous for fast bullets) and a Collider.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

[RequireComponent(typeof(Rigidbody))]
public class Projectile : MonoBehaviour
{
    [SerializeField] private float speed = 30f;
    [SerializeField] private int damage = 10;
    [SerializeField] private float lifetime = 3f;

    public GameObject Owner { get; set; }               // set by the weapon so we do not hit ourselves

    void Start()
    {
        GetComponent<Rigidbody>().velocity = transform.forward * speed;
        Destroy(gameObject, lifetime);                  // timed self-destruction
    }

    void OnCollisionEnter(Collision collision)
    {
        if (collision.gameObject == Owner) return;
        Health target = collision.gameObject.GetComponent<Health>();
        if (target != null) target.TakeDamage(damage);
        Destroy(gameObject);
    }
}
