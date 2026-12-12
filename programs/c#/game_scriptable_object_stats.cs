// Course: CSC479 Game Technology
// Unit 1: Tuning Game Systems / Unit 3: Communicating your Designs (tables) - data-driven design
// Game balance numbers live in ScriptableObject assets instead of code, so a
// designer can create "Goblin", "Orc" and "Boss" stats in the Project window
// and tune them (like a spreadsheet row) without touching scripts. A small
// MonoBehaviour applies the stats; a context-menu item prints a DPS table.
// Unity: save as EnemyStats.cs (the ScriptableObject class) - Unity requires it in its own file;
// put StatsUser in a second file StatsUser.cs. Create assets via Assets > Create > Game > Enemy Stats.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

[CreateAssetMenu(fileName = "NewEnemyStats", menuName = "Game/Enemy Stats")]
public class EnemyStats : ScriptableObject
{
    public string displayName = "Goblin";
    [Min(1)] public int maxHealth = 50;
    [Min(0)] public int damage = 5;
    [Range(0.1f, 5f)] public float attacksPerSecond = 1f;
    [Range(0f, 1f)] public float hitChance = 0.8f;
    public float moveSpeed = 3f;
    public int scoreValue = 10;

    // expected damage per second: a number designers compare across enemies
    public float Dps => damage * attacksPerSecond * hitChance;

    [ContextMenu("Print balance row")]
    private void PrintRow() =>
        Debug.Log($"{displayName}: HP {maxHealth}, DPS {Dps:F1}, time to kill at 10 DPS {maxHealth / 10f:F1}s, score {scoreValue}");
}

// ---- StatsUser.cs (separate file in Unity) ----
public class StatsUser : MonoBehaviour
{
    [SerializeField] private EnemyStats stats;          // drag a stats asset here; many enemies share it

    void Start()
    {
        name = stats.displayName;
        Debug.Log($"{stats.displayName} spawned with {stats.maxHealth} HP, {stats.Dps:F1} DPS");
        // e.g. GetComponent<UnityEngine.AI.NavMeshAgent>().speed = stats.moveSpeed;
    }
}
