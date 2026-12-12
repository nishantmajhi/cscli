// Course: CSC479 Game Technology
// Lab (Unity) - enemy navigation with the NavMesh (Unity's built-in A* pathfinding)
// A NavMeshAgent roams to random reachable points (NavMesh.SamplePosition) and
// switches to following the player when close; SetDestination does the path
// planning and steering around obstacles. See game_astar_pathfinding.cs for the algorithm.
// Unity: bake a NavMesh (AI Navigation package: NavMeshSurface > Bake, or Window > AI >
// Navigation in older versions); save as NavEnemy.cs on an enemy with a NavMeshAgent.
// Needs UnityEngine.AI; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;
using UnityEngine.AI;

[RequireComponent(typeof(NavMeshAgent))]
public class NavEnemy : MonoBehaviour
{
    [SerializeField] private Transform player;
    [SerializeField] private float detectRange = 12f;
    [SerializeField] private float roamRadius = 15f;

    private NavMeshAgent agent;

    void Awake()
    {
        agent = GetComponent<NavMeshAgent>();
        agent.stoppingDistance = 1.5f;                    // stop before bumping into the target
    }

    void Update()
    {
        if (player != null && Vector3.Distance(transform.position, player.position) < detectRange)
        {
            agent.speed = 5f;
            agent.SetDestination(player.position);        // re-plans as the player moves
        }
        else if (!agent.pathPending && agent.remainingDistance <= agent.stoppingDistance)
        {
            agent.speed = 2f;
            agent.SetDestination(RandomPoint());          // wander when idle
        }
    }

    private Vector3 RandomPoint()
    {
        Vector3 random = transform.position + Random.insideUnitSphere * roamRadius;
        // snap the random point onto the walkable NavMesh (within 2 units)
        return NavMesh.SamplePosition(random, out NavMeshHit hit, 2f, NavMesh.AllAreas) ? hit.position : transform.position;
    }
}
