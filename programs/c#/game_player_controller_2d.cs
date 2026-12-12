// Course: CSC479 Game Technology
// Lab (Unity) / Unit 2: Digital Prototyping - a 2D platformer control scheme
// Rigidbody2D movement with jump, ground check (OverlapCircle), sprite
// flipping, and two "game feel" tricks found by playtesting: coyote time (jump
// shortly after leaving a ledge) and jump buffering (press slightly early),
// plus a short hop when the button is released early.
// Unity: save as PlayerController2D.cs; needs Rigidbody2D, Collider2D, SpriteRenderer and a
// GroundCheck child; set the Ground layer. Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

[RequireComponent(typeof(Rigidbody2D))]
public class PlayerController2D : MonoBehaviour
{
    [Header("Movement")]
    [SerializeField] private float runSpeed = 7f;
    [SerializeField] private float jumpVelocity = 12f;
    [SerializeField] private float coyoteTime = 0.1f;       // seconds after leaving ground
    [SerializeField] private float jumpBufferTime = 0.1f;   // seconds before landing

    [Header("Ground check")]
    [SerializeField] private Transform groundCheck;
    [SerializeField] private float groundRadius = 0.1f;
    [SerializeField] private LayerMask groundLayer;

    private Rigidbody2D rb;
    private SpriteRenderer sprite;
    private float horizontal;
    private float coyoteCounter;
    private float bufferCounter;

    public bool IsGrounded { get; private set; }
    public float Speed => Mathf.Abs(rb.velocity.x);           // read by the animation script

    void Awake()
    {
        rb = GetComponent<Rigidbody2D>();
        sprite = GetComponent<SpriteRenderer>();
    }

    void Update()
    {
        horizontal = Input.GetAxisRaw("Horizontal");
        IsGrounded = Physics2D.OverlapCircle(groundCheck.position, groundRadius, groundLayer);

        coyoteCounter = IsGrounded ? coyoteTime : coyoteCounter - Time.deltaTime;
        bufferCounter = Input.GetButtonDown("Jump") ? jumpBufferTime : bufferCounter - Time.deltaTime;

        if (bufferCounter > 0f && coyoteCounter > 0f)
        {
            rb.velocity = new Vector2(rb.velocity.x, jumpVelocity);
            bufferCounter = 0f;
            coyoteCounter = 0f;
        }

        // variable jump height: releasing the button cuts the upward speed
        if (Input.GetButtonUp("Jump") && rb.velocity.y > 0f)
            rb.velocity = new Vector2(rb.velocity.x, rb.velocity.y * 0.5f);

        if (horizontal != 0f) sprite.flipX = horizontal < 0f;     // face the moving direction
    }

    void FixedUpdate()
    {
        rb.velocity = new Vector2(horizontal * runSpeed, rb.velocity.y);   // set speed directly: snappy control
    }
}
