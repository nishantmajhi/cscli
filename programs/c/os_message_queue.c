/* Course: CSC264 Operating Systems
 * Unit 2: Process Management - IPC by message passing (System V queue)
 * msgget() creates a kernel message queue; the child sends typed messages
 * with msgsnd() and the parent receives them with msgrcv(). Message type 2
 * is received before type 1 to show selective receive.
 * Build: gcc -Wall -Wextra -std=c11 os_message_queue.c -o os_message_queue
 * Run:   ./os_message_queue
 */
#define _DEFAULT_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ipc.h>
#include <sys/msg.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

struct message {
    long mtype;        /* must be first and > 0 */
    char mtext[64];
};

int main(void) {
    /* IPC_PRIVATE: new queue, shared with the child through fork() */
    int qid = msgget(IPC_PRIVATE, IPC_CREAT | 0600);
    if (qid == -1) {
        perror("msgget");
        return EXIT_FAILURE;
    }
    printf("Message queue id = %d\n", qid);

    fflush(stdout); /* flush first so buffered output is not copied into the child */
    pid_t pid = fork();
    if (pid == 0) {                       /* child: sender */
        struct message m;
        const char *texts[] = {"normal message A", "URGENT message", "normal message B"};
        long types[] = {1, 2, 1};
        for (int i = 0; i < 3; i++) {
            m.mtype = types[i];
            snprintf(m.mtext, sizeof m.mtext, "%s", texts[i]);
            msgsnd(qid, &m, strlen(m.mtext) + 1, 0);
            printf("Child sent (type %ld): %s\n", m.mtype, m.mtext);
        }
        fflush(stdout); /* _exit() does not flush stdio buffers */
        _exit(0);
    }

    wait(NULL);                           /* let the child send everything */
    struct message m;
    /* receive type 2 first, then any remaining messages (type 0 = any) */
    if (msgrcv(qid, &m, sizeof m.mtext, 2, 0) >= 0)
        printf("Parent received (type %ld): %s\n", m.mtype, m.mtext);
    while (msgrcv(qid, &m, sizeof m.mtext, 0, IPC_NOWAIT) >= 0)
        printf("Parent received (type %ld): %s\n", m.mtype, m.mtext);

    msgctl(qid, IPC_RMID, NULL);          /* delete the queue */
    printf("Queue removed\n");
    return EXIT_SUCCESS;
}
