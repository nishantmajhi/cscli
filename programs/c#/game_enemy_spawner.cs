// Course: CSC479 Game Technology
// Lab (Unity) / Unit 1: System Dynamics - spawning prefabs in waves with rising difficulty
// A coroutine spawns enemy prefabs at random spawn points or inside a radius,
// limits how many are alive at once, and shortens the interval every wave
// (a tunable difficulty curve). Destroyed enemies are removed from the list.
// Unity: save as EnemySpawner.cs on an empty object; assign the enemy prefab and spawn points.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class EnemySpawner : MonoBehaviour
{
    [SerializeField] private GameObject enemyPrefab;
    [SerializeField] private Transform[] spawnPoints;          // if empty, use a random point in the radius
    [SerializeField] private float spawnRadius = 10f;
    [SerializeField] private int maxAlive = 8;
    [SerializeField] private int enemiesPerWave = 5;
    [SerializeField] private float startInterval = 2f;
    [SerializeField] private float intervalMultiplier = 0.85f; // each wave spawns 15% faster
    [SerializeField] private float minInterval = 0.4f;

    private readonly List<GameObject> alive = new List<GameObject>();
    public int Wave { get; private set; }

    void Start() => StartCoroutine(SpawnWaves());

    private IEnumerator SpawnWaves()
    {
        float interval = startInterval;
        while (true)
        {
            Wave++;
            Debug.Log($"Wave {Wave}: {enemiesPerWave} enemies every {interval:F2}s");
            for (int i = 0; i < enemiesPerWave; i++)
            {
                // destroyed GameObjects compare equal to null, so RemoveAll drops dead enemies
                yield return new WaitUntil(() => { alive.RemoveAll(e => e == null); return alive.Count < maxAlive; });
                alive.Add(Instantiate(enemyPrefab, PickPosition(), Quaternion.identity));
                yield return new WaitForSeconds(interval);
            }
            yield return new WaitUntil(() => { alive.RemoveAll(e => e == null); return alive.Count == 0; });   // wave cleared
            enemiesPerWave += 2;
            interval = Mathf.Max(minInterval, interval * intervalMultiplier);
            yield return new WaitForSeconds(3f);                // breathing space between waves (pacing)
        }
    }

    private Vector3 PickPosition()
    {
        if (spawnPoints != null && spawnPoints.Length > 0)
            return spawnPoints[Random.Range(0, spawnPoints.Length)].position;   // int Range: max is exclusive
        Vector2 p = Random.insideUnitCircle * spawnRadius;
        return transform.position + new Vector3(p.x, 0f, p.y);
    }

    void OnDrawGizmos()
    {
        Gizmos.color = Color.yellow;
        Gizmos.DrawWireSphere(transform.position, spawnRadius);
    }
}
