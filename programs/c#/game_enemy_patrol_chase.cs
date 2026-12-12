// Course: CSC479 Game Technology
// Lab (Unity) - simple enemy AI: patrol, chase, attack as a state machine
// The enemy walks between waypoints, chases the player when it is within
// sight range AND visible (raycast line of sight), attacks in melee range with
// a cooldown, and gives up when the player escapes. See game_enemy_state_machine.cs
// for the same logic as a console program.
// Unity: save as EnemyAI.cs on an enemy (Collider; tag the player "Player"); assign waypoints
// and the obstacle layers. Uses Health.cs. Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class EnemyAI : MonoBehaviour
{
    private enum State { Patrol, Chase, Attack }

    [SerializeField] private Transform[] waypoints;
    [SerializeField] private float patrolSpeed = 2f;
    [SerializeField] private float chaseSpeed = 4f;
    [SerializeField] private float sightRange = 10f;
    [SerializeField] private float loseRange = 15f;
    [SerializeField] private float attackRange = 1.5f;
    [SerializeField] private float attackCooldown = 1f;
    [SerializeField] private int attackDamage = 10;
    [SerializeField] private LayerMask obstacleMask;

    private State state = State.Patrol;
    private int waypointIndex;
    private Transform player;
    private float nextAttackTime;

    void Start()
    {
        GameObject p = GameObject.FindGameObjectWithTag("Player");
        if (p != null) player = p.transform;
    }

    void Update()
    {
        if (player == null) return;
        float distance = Vector3.Distance(transform.position, player.position);

        // ---- transitions ----
        switch (state)
        {
            case State.Patrol:
                if (distance < sightRange && CanSeePlayer()) state = State.Chase;
                break;
            case State.Chase:
                if (distance <= attackRange) state = State.Attack;
                else if (distance > loseRange) state = State.Patrol;
                break;
            case State.Attack:
                if (distance > attackRange) state = State.Chase;
                break;
        }

        // ---- actions ----
        switch (state)
        {
            case State.Patrol: Patrol(); break;
            case State.Chase: MoveTowards(player.position, chaseSpeed); break;
            case State.Attack: Attack(); break;
        }
    }

    private void Patrol()
    {
        if (waypoints == null || waypoints.Length == 0) return;
        Vector3 target = waypoints[waypointIndex].position;
        MoveTowards(target, patrolSpeed);
        if (Vector3.Distance(transform.position, target) < 0.2f)
            waypointIndex = (waypointIndex + 1) % waypoints.Length;     // loop the route
    }

    private void MoveTowards(Vector3 target, float speed)
    {
        target.y = transform.position.y;                                // stay on the ground plane
        transform.position = Vector3.MoveTowards(transform.position, target, speed * Time.deltaTime);
        Vector3 dir = target - transform.position;
        if (dir.sqrMagnitude > 0.001f)
            transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(dir), 10f * Time.deltaTime);
    }

    private void Attack()
    {
        transform.LookAt(new Vector3(player.position.x, transform.position.y, player.position.z));
        if (Time.time < nextAttackTime) return;
        nextAttackTime = Time.time + attackCooldown;
        Health h = player.GetComponent<Health>();
        if (h != null) h.TakeDamage(attackDamage);
    }

    private bool CanSeePlayer()
    {
        Vector3 eye = transform.position + Vector3.up;
        Vector3 toPlayer = player.position - eye;
        return !Physics.Raycast(eye, toPlayer.normalized, toPlayer.magnitude, obstacleMask);   // nothing in between
    }

    void OnDrawGizmosSelected()
    {
        Gizmos.color = Color.yellow; Gizmos.DrawWireSphere(transform.position, sightRange);
        Gizmos.color = Color.red; Gizmos.DrawWireSphere(transform.position, attackRange);
    }
}
