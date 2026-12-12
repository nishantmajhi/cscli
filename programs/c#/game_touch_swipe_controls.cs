// Course: CSC479 Game Technology
// Lab (Unity) / Unit 2: Designing Control Schemes - mobile touch: tap, swipe and drag
// Turns raw touches into game actions for an endless-runner style control
// scheme: tap = jump, swipe left/right = change lane, swipe down = slide.
// A swipe must be long and quick enough (thresholds in screen fractions so it
// works on any resolution). The mouse simulates one finger in the Editor.
// Unity: save as SwipeControls.cs on the player. Needs UnityEngine; not compiled with Unity here (type-checked against a stand-in API).
using UnityEngine;

public class SwipeControls : MonoBehaviour
{
    [SerializeField] private float minSwipeFraction = 0.08f;   // 8% of the screen width
    [SerializeField] private float maxSwipeSeconds = 0.5f;
    [SerializeField] private float laneWidth = 2.5f;

    private Vector2 startPos;
    private float startTime;
    private int lane;                                          // -1, 0, 1

    void Update()
    {
        if (Input.touchCount > 0)
        {
            Touch t = Input.GetTouch(0);
            if (t.phase == TouchPhase.Began) Begin(t.position);
            else if (t.phase == TouchPhase.Ended) End(t.position);
        }
        else                                                   // mouse for testing in the Editor
        {
            if (Input.GetMouseButtonDown(0)) Begin(Input.mousePosition);
            if (Input.GetMouseButtonUp(0)) End(Input.mousePosition);
        }

        // smooth lane movement
        Vector3 p = transform.position;
        p.x = Mathf.MoveTowards(p.x, lane * laneWidth, 15f * Time.deltaTime);
        transform.position = p;
    }

    private void Begin(Vector2 pos) { startPos = pos; startTime = Time.time; }

    private void End(Vector2 pos)
    {
        Vector2 delta = pos - startPos;
        float minDistance = Screen.width * minSwipeFraction;
        bool quick = Time.time - startTime <= maxSwipeSeconds;

        if (delta.magnitude < minDistance || !quick) { Debug.Log("Tap -> jump"); return; }

        if (Mathf.Abs(delta.x) > Mathf.Abs(delta.y))           // mostly horizontal
        {
            lane = Mathf.Clamp(lane + (delta.x > 0 ? 1 : -1), -1, 1);
            Debug.Log("Swipe " + (delta.x > 0 ? "right" : "left") + " -> lane " + lane);
        }
        else
        {
            Debug.Log(delta.y > 0 ? "Swipe up -> jump" : "Swipe down -> slide");
        }
    }
}
