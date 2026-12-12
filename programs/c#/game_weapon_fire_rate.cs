// Course: CSC479 Game Technology
// Lab (Unity) - spawning prefabs with Instantiate: a weapon with fire rate and ammo
// Holding Fire1 creates projectile prefabs at a muzzle point no faster than
// the fire rate (a cooldown timer using Time.time), uses ammo (a resource),
// and reloads with R using a coroutine.
// Unity: save as Weapon.cs on the player; assign the Projectile prefab (game_projectile.cs)
// and an empty "Muzzle" child. Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using System.Collections;
using UnityEngine;

public class Weapon : MonoBehaviour
{
    [SerializeField] private Projectile projectilePrefab;
    [SerializeField] private Transform muzzle;
    [SerializeField] private float shotsPerSecond = 5f;
    [SerializeField] private int magazineSize = 12;
    [SerializeField] private float reloadSeconds = 1.5f;

    private float nextShotTime;
    private int ammo;
    private bool reloading;

    public int Ammo => ammo;

    void Start() => ammo = magazineSize;

    void Update()
    {
        if (reloading) return;
        if (Input.GetKeyDown(KeyCode.R) && ammo < magazineSize) { StartCoroutine(Reload()); return; }

        if (Input.GetButton("Fire1") && Time.time >= nextShotTime)
        {
            if (ammo <= 0) { StartCoroutine(Reload()); return; }
            nextShotTime = Time.time + 1f / shotsPerSecond;          // cooldown
            Projectile p = Instantiate(projectilePrefab, muzzle.position, muzzle.rotation);
            p.Owner = gameObject;
            ammo--;
        }
    }

    private IEnumerator Reload()
    {
        reloading = true;
        Debug.Log("Reloading...");
        yield return new WaitForSeconds(reloadSeconds);
        ammo = magazineSize;
        reloading = false;
    }
}
