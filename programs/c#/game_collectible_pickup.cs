// Course: CSC479 Game Technology
// Lab (Unity) / Unit 1: Formal Elements - resources: a collectible coin
// The coin spins and bobs to attract attention (feedback), and when the player
// walks through its trigger it adds score through GameManager, plays a sound
// at its position (the coin itself is destroyed at once) and disappears.
// Unity: save as Collectible.cs on a coin with a Collider (Is Trigger ticked); tag the player
// "Player"; needs GameManager.cs (game_game_manager_score_ui.cs) in the scene.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class Collectible : MonoBehaviour
{
    [SerializeField] private int value = 10;
    [SerializeField] private float spinSpeed = 90f;      // degrees per second
    [SerializeField] private float bobHeight = 0.25f;
    [SerializeField] private AudioClip pickupSound;

    private Vector3 startPosition;

    void Start() => startPosition = transform.position;

    void Update()
    {
        transform.Rotate(0f, spinSpeed * Time.deltaTime, 0f, Space.World);
        transform.position = startPosition + Vector3.up * Mathf.Sin(Time.time * 2f) * bobHeight;
    }

    void OnTriggerEnter(Collider other)
    {
        if (!other.CompareTag("Player")) return;
        if (GameManager.Instance != null) GameManager.Instance.AddScore(value);
        if (pickupSound != null) AudioSource.PlayClipAtPoint(pickupSound, transform.position);
        Destroy(gameObject);
    }
}
