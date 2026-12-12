/* Course: CSC211 Data Structures and Algorithms
 * Unit 3.2: Queue Applications
 * Round-robin CPU scheduling: processes wait in a circular queue; each
 * gets a fixed time quantum and, if unfinished, rejoins the rear.
 * Build: gcc -Wall -Wextra -std=c11 dsa_queue_application.c -o dsa_queue_application
 * Run:   ./dsa_queue_application        (no input)
 */
#include <stdio.h>

#define MAX 10
#define QUANTUM 3

int queue[MAX], front = 0, rear = -1, count = 0;

void enqueue(int x) { rear = (rear + 1) % MAX; queue[rear] = x; count++; }
int dequeue(void) { int x = queue[front]; front = (front + 1) % MAX; count--; return x; }

int main(void) {
    const char *name[] = {"P1", "P2", "P3", "P4"};
    int burst[] = {7, 4, 9, 2}, remaining[4], finish[4];
    int n = 4, clock = 0;
    for (int i = 0; i < n; i++) { remaining[i] = burst[i]; enqueue(i); }   /* all arrive at t=0 */

    printf("Gantt chart (quantum %d):\n", QUANTUM);
    while (count > 0) {
        int p = dequeue();
        int run = remaining[p] < QUANTUM ? remaining[p] : QUANTUM;
        printf("  t=%2d..%2d  %s\n", clock, clock + run, name[p]);
        clock += run;
        remaining[p] -= run;
        if (remaining[p] > 0) enqueue(p);       /* back to the rear of the queue */
        else finish[p] = clock;
    }

    double totalWait = 0, totalTurn = 0;
    printf("\nProcess Burst Finish Turnaround Waiting\n");
    for (int i = 0; i < n; i++) {
        int turnaround = finish[i], waiting = turnaround - burst[i];
        printf("%-7s %5d %6d %10d %7d\n", name[i], burst[i], finish[i], turnaround, waiting);
        totalWait += waiting;
        totalTurn += turnaround;
    }
    printf("Average turnaround = %.2f, average waiting = %.2f\n", totalTurn / n, totalWait / n);
    return 0;
}
