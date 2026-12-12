// Course: CSC479 Game Technology
// Lab (Unity) / Unit 1: Formal Elements - resources and conflict: a reusable health component
// TakeDamage/Heal with clamping, short invincibility after a hit, a UI Slider
// health bar, and UnityEvents (OnDamaged, OnDied) so designers wire effects in
// the Inspector without code. Used by the raycast, projectile and enemy scripts.
// Unity: save as Health.cs on the player or an enemy; optionally assign a UI Slider.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class Health : MonoBehaviour
{
    [SerializeField] private int maxHealth = 100;
    [SerializeField] private float invincibleSeconds = 0.5f;
    [SerializeField] private Slider healthBar;                 // optional
    [SerializeField] private bool destroyOnDeath = true;

    public UnityEvent<int> OnDamaged;                          // passes the remaining health
    public UnityEvent OnDied;

    public int Current { get; private set; }
    public bool IsDead => Current <= 0;
    private float invincibleUntil;

    void Awake()
    {
        Current = maxHealth;
        if (healthBar != null) { healthBar.maxValue = maxHealth; healthBar.value = Current; }
    }

    public void TakeDamage(int amount)
    {
        if (IsDead || Time.time < invincibleUntil || amount <= 0) return;
        Current = Mathf.Max(Current - amount, 0);
        invincibleUntil = Time.time + invincibleSeconds;       // "i-frames" after a hit
        UpdateBar();
        OnDamaged?.Invoke(Current);
        if (IsDead) Die();
    }

    public void Heal(int amount)
    {
        if (IsDead) return;
        Current = Mathf.Min(Current + amount, maxHealth);
        UpdateBar();
    }

    private void Die()
    {
        OnDied?.Invoke();
        if (CompareTag("Player"))
        {
            if (GameManager.Instance != null) GameManager.Instance.LoseLife();
        }
        else if (GameManager.Instance != null)
        {
            GameManager.Instance.AddScore(50);                   // reward for defeating an enemy
        }
        if (destroyOnDeath) Destroy(gameObject);
    }

    private void UpdateBar()
    {
        if (healthBar != null) healthBar.value = Current;
    }
}
