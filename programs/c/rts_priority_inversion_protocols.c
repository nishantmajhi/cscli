/* Course: CSC485 Real Time Systems
 * Unit 6: Resources and Resource Access Control
 * Discrete-time simulation of priority inversion and of the protocols that
 * control it: no protocol, non-preemptive critical sections (NPCS), basic
 * priority inheritance (PIP), basic priority ceiling (PCP) and the
 * stack-based / immediate ceiling-priority protocol (ICPP). Scenario 1
 * shows unbounded inversion; scenario 2 shows PIP deadlocking on nested
 * locks while the ceiling protocols prevent it.
 * Build: gcc -Wall -Wextra -std=c11 rts_priority_inversion_protocols.c -o rts_priority_inversion_protocols
 * Run:   ./rts_priority_inversion_protocols
 */
#include <stdio.h>
#include <string.h>

#define MAXJ 4
#define MAXR 3
#define MAXT 60

enum protocol { NONE, NPCS, PIP, PCP, ICPP };
static const char *pname[] = {"No protocol", "Non-preemptive critical sections",
                              "Priority inheritance (PIP)", "Priority ceiling (PCP)",
                              "Ceiling priority / stack-based (ICPP)"};

/* A job's script is a string of steps: "C3" compute 3 units, "La" lock
 * resource a, "Ua" unlock resource a. Bigger priority number = higher. */
struct job {
    char name;
    int prio, release;
    const char *script;
    /* run-time state */
    int pc, left, done, finish, blocked, eff;
};

static struct job jobs[MAXJ];
static int njobs, holder[MAXR], ceiling[MAXR];
static enum protocol proto;

static int holds_any(int j) {
    for (int r = 0; r < MAXR; r++) if (holder[r] == j) return 1;
    return 0;
}

/* effective priority, including inheritance and ceilings */
static void compute_priorities(int time) {
    for (int j = 0; j < njobs; j++) {
        /* priorities are doubled so that "ceiling + 1" can mean: just above every
         * job with that priority (needed for ICPP ties) */
        jobs[j].eff = 2 * jobs[j].prio;
        if (proto == NPCS && holds_any(j)) jobs[j].eff = 1000;  /* cannot be preempted */
        if (proto == ICPP)
            for (int r = 0; r < MAXR; r++)
                if (holder[r] == j && 2 * ceiling[r] + 1 > jobs[j].eff) jobs[j].eff = 2 * ceiling[r] + 1;
    }
    if (proto == PIP || proto == PCP) {
        /* a job blocked on a resource lends its priority to the holder (transitively) */
        for (int pass = 0; pass < njobs; pass++)
            for (int j = 0; j < njobs; j++) {
                int b = jobs[j].blocked;
                if (b < 0 || jobs[j].release > time) continue;
                if (jobs[b].eff < jobs[j].eff) jobs[b].eff = jobs[j].eff;
            }
    }
}

/* returns -1 if job j may lock resource r now, else the index of the blocking job */
static int lock_blocker(int j, int r) {
    if (holder[r] >= 0 && holder[r] != j) return holder[r];
    if (proto == PCP) {
        /* may lock only if its priority is higher than the ceilings of all
         * resources locked by OTHER jobs (the system ceiling) */
        int sys = -1, who = -1;
        for (int k = 0; k < MAXR; k++)
            if (holder[k] >= 0 && holder[k] != j && ceiling[k] > sys) { sys = ceiling[k]; who = holder[k]; }
        if (who >= 0 && jobs[j].prio <= sys) return who;
    }
    return -1;
}

static void run_scenario(void) {
    char line[MAXJ][MAXT + 1];
    for (int r = 0; r < MAXR; r++) holder[r] = -1;
    for (int j = 0; j < njobs; j++) {
        jobs[j].pc = 0; jobs[j].left = 0; jobs[j].done = 0; jobs[j].finish = -1;
        memset(line[j], ' ', MAXT);
        line[j][MAXT] = '\0';
    }

    int time, end = 0, deadlock = 0;
    for (time = 0; time < MAXT; time++) {
        int all_done = 1;
        for (int j = 0; j < njobs; j++) { jobs[j].blocked = -1; if (!jobs[j].done) all_done = 0; }
        if (all_done) break;

        int running = -1;
        for (;;) {
            compute_priorities(time);
            int pick = -1;
            for (int j = 0; j < njobs; j++)
                if (!jobs[j].done && jobs[j].release <= time && jobs[j].blocked < 0 &&
                    (pick < 0 || jobs[j].eff > jobs[pick].eff)) pick = j;
            if (pick < 0) break;
            struct job *J = &jobs[pick];
            /* execute zero-time lock/unlock steps until a compute step */
            int progress = 1;
            while (J->left == 0 && progress) {
                const char *s = J->script + J->pc;
                while (*s == ' ') s++, J->pc++;
                if (*s == '\0') { J->done = 1; J->finish = time; break; }
                int r = s[1] - 'a';
                if (s[0] == 'C') { J->left = s[1] - '0'; J->pc += 2; }
                else if (s[0] == 'U') { holder[r] = -1; J->pc += 2; }
                else if (s[0] == 'L') {
                    int b = lock_blocker(pick, r);
                    if (b >= 0) { J->blocked = b; progress = 0; }
                    else { holder[r] = pick; J->pc += 2; }
                }
            }
            if (J->done || J->blocked >= 0) continue;   /* choose again */
            running = pick;
            break;
        }

        for (int j = 0; j < njobs; j++) {
            if (jobs[j].release > time || jobs[j].done) continue;
            line[j][time] = j == running ? '#' : (jobs[j].blocked >= 0 ? 'b' : '.');
        }
        if (running < 0) {
            int waiting = 0;
            for (int j = 0; j < njobs; j++) if (!jobs[j].done && jobs[j].release <= time) waiting++;
            int future = 0;
            for (int j = 0; j < njobs; j++) if (!jobs[j].done && jobs[j].release > time) future++;
            if (waiting && !future) { deadlock = 1; end = time + 1; break; }
            continue;
        }
        struct job *R = &jobs[running];
        if (--R->left == 0) {
            /* compute step finished: release locks that follow at once, and
             * notice the end of the script, so others see it next tick */
            const char *s = R->script + R->pc;
            while (*s == ' ' || *s == 'U') {
                if (*s == 'U') holder[s[1] - 'a'] = -1, s++, R->pc++;
                s++, R->pc++;
            }
            if (*s == '\0') { R->done = 1; R->finish = time + 1; }
        }
        end = time + 1;
    }

    printf("  time       ");
    for (int t = 0; t < end; t += 5) printf("%-5d", t);
    printf("\n");
    for (int j = 0; j < njobs; j++)
        printf("  %c (prio %d) %.*s  %s\n", jobs[j].name, jobs[j].prio, end, line[j],
               jobs[j].done ? "" : "(never finished)");
    if (deadlock) printf("  DEADLOCK: every remaining job is blocked\n");
    for (int j = 0; j < njobs; j++)
        if (jobs[j].done)
            printf("  %c: released %d, finished %d, response time %d\n", jobs[j].name,
                   jobs[j].release, jobs[j].finish, jobs[j].finish - jobs[j].release);
}

static void set_ceilings(void) {
    for (int r = 0; r < MAXR; r++) ceiling[r] = 0;
    for (int j = 0; j < njobs; j++)
        for (const char *s = jobs[j].script; *s; s++)
            if (*s == 'L' && jobs[j].prio > ceiling[s[1] - 'a']) ceiling[s[1] - 'a'] = jobs[j].prio;
}

int main(void) {
    printf("Legend: # running, . ready but preempted, b blocked on a resource\n");

    struct job s1[] = {
        {'H', 3, 3, "C1 La C1 Ua C1", 0, 0, 0, 0, 0, 0},
        {'M', 2, 2, "C5", 0, 0, 0, 0, 0, 0},
        {'L', 1, 0, "C1 La C4 Ua C1", 0, 0, 0, 0, 0, 0},
    };
    printf("\nScenario 1: L locks resource a, H needs a, medium job M preempts L\n");
    for (proto = NONE; proto <= ICPP; proto++) {
        memcpy(jobs, s1, sizeof s1);
        njobs = 3;
        set_ceilings();
        printf("\n%s\n", pname[proto]);
        run_scenario();
    }

    struct job s2[] = {
        {'H', 2, 2, "C1 Lb C1 La C1 Ua Ub C1", 0, 0, 0, 0, 0, 0},
        {'L', 1, 0, "C1 La C2 Lb C1 Ub Ua C1", 0, 0, 0, 0, 0, 0},
    };
    printf("\nScenario 2: nested locks in opposite order (L: a then b, H: b then a)\n");
    enum protocol list[] = {PIP, PCP, ICPP};
    for (int k = 0; k < 3; k++) {
        proto = list[k];
        memcpy(jobs, s2, sizeof s2);
        njobs = 2;
        set_ceilings();
        printf("\n%s\n", pname[proto]);
        run_scenario();
    }
    return 0;
}
