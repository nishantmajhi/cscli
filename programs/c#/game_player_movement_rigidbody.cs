// Course: CSC479 Game Technology
// Lab (Unity) / Unit 2: Digital Prototyping - physics-based movement with Rigidbody (forces, jumping)
// Input is read in Update (every frame) but forces are applied in FixedUpdate
// (every physics step). Shows AddForce with ForceMode, a speed limit, jumping
// with an impulse, and a ground check with Physics.CheckSphere.
// Unity: save as PlayerRigidbodyController.cs; the player needs a Rigidbody and a Collider;
// create an empty child "GroundCheck" at the feet and set the Ground layer mask.
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API). (Unity 6 renames velocity to linearVelocity.)
using UnityEngine;

[RequireComponent(typeof(Rigidbody))]
public class PlayerRigidbodyController : MonoBehaviour
{
    [SerializeField] private float acceleration = 30f;
    [SerializeField] private float maxSpeed = 6f;
    [SerializeField] private float jumpImpulse = 6f;
    [SerializeField] private Transform groundCheck;
    [SerializeField] private float groundRadius = 0.2f;
    [SerializeField] private LayerMask groundMask;

    private Rigidbody rb;
    private Vector3 input;
    private bool jumpRequested;
    private bool isGrounded;

    void Awake()
    {
        rb = GetComponent<Rigidbody>();
        rb.freezeRotation = true;                       // stop the capsule from tipping over
    }

    void Update()
    {
        input = new Vector3(Input.GetAxisRaw("Horizontal"), 0f, Input.GetAxisRaw("Vertical")).normalized;
        if (Input.GetButtonDown("Jump")) jumpRequested = true;   // remember it until the next physics step
    }

    void FixedUpdate()
    {
        isGrounded = Physics.CheckSphere(groundCheck.position, groundRadius, groundMask);

        // continuous force, scaled by mass: ForceMode.Force (use Acceleration to ignore mass)
        rb.AddForce(input * acceleration, ForceMode.Force);

        // limit horizontal speed but keep the vertical (falling) speed
        Vector3 flat = new Vector3(rb.velocity.x, 0f, rb.velocity.z);
        if (flat.magnitude > maxSpeed)
        {
            Vector3 limited = flat.normalized * maxSpeed;
            rb.velocity = new Vector3(limited.x, rb.velocity.y, limited.z);
        }

        if (jumpRequested && isGrounded)
        {
            rb.AddForce(Vector3.up * jumpImpulse, ForceMode.Impulse);   // instant change of momentum
        }
        jumpRequested = false;
    }

    void OnDrawGizmosSelected()                        // shows the ground-check sphere in the Scene view
    {
        if (groundCheck == null) return;
        Gizmos.color = isGrounded ? Color.green : Color.red;
        Gizmos.DrawWireSphere(groundCheck.position, groundRadius);
    }
}
