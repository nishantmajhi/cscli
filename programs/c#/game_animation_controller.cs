// Course: CSC479 Game Technology
// Lab (Unity) - driving an Animator Controller with parameters
// The Animator Controller (a visual state machine) has parameters Speed (float),
// Grounded (bool), Jump and Hurt (triggers); transitions use them as
// conditions, e.g. Idle -> Run when Speed > 0.1. This script only feeds the
// parameters each frame, using hashed IDs for speed, and receives an Animation Event.
// Unity: create the parameters in the Animator window; save as PlayerAnimation.cs on the player
// with an Animator and PlayerController2D (game_player_controller_2d.cs).
// Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

[RequireComponent(typeof(Animator))]
public class PlayerAnimation : MonoBehaviour
{
    // StringToHash once instead of passing strings every frame
    private static readonly int SpeedId = Animator.StringToHash("Speed");
    private static readonly int GroundedId = Animator.StringToHash("Grounded");
    private static readonly int JumpId = Animator.StringToHash("Jump");
    private static readonly int HurtId = Animator.StringToHash("Hurt");

    private Animator animator;
    private PlayerController2D controller;

    void Awake()
    {
        animator = GetComponent<Animator>();
        controller = GetComponent<PlayerController2D>();
    }

    void Update()
    {
        animator.SetFloat(SpeedId, controller.Speed, 0.05f, Time.deltaTime);   // damped for smooth blending
        animator.SetBool(GroundedId, controller.IsGrounded);

        if (controller.IsGrounded && Input.GetButtonDown("Jump"))
            animator.SetTrigger(JumpId);                                       // one-shot transition
    }

    // call from Health.OnDamaged in the Inspector
    public void PlayHurt() => animator.SetTrigger(HurtId);

    // Animation Event: add it on the frame where a foot touches the ground in the Run clip
    public void OnFootstep() => Debug.Log("footstep (play a sound here)");

    // which state is playing right now?
    public bool IsInState(string stateName) => animator.GetCurrentAnimatorStateInfo(0).IsName(stateName);
}
