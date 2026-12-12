/* Course: CSC263 Computer Networks
 * Unit 3: Data Link Layer - Channel allocation: Pure and Slotted ALOHA
 * Prints the theoretical throughput S = G e^(-2G) (pure) and S = G e^(-G)
 * (slotted) for several offered loads G, and checks slotted ALOHA with a
 * small random simulation.
 * Build: gcc -Wall -Wextra -std=c11 cn_aloha_throughput.c -o cn_aloha_throughput -lm
 * Run:   ./cn_aloha_throughput
 */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

/* simulate slotted ALOHA: N stations, each sends in a slot with prob p */
static double simulate_slotted(int stations, double G, int slots) {
    double p = G / stations;
    int success = 0;
    for (int s = 0; s < slots; s++) {
        int senders = 0;
        for (int i = 0; i < stations; i++)
            if ((double)rand() / RAND_MAX < p) senders++;
        if (senders == 1) success++;           /* exactly one sender = success */
    }
    return (double)success / slots;
}

int main(void) {
    srand(42);
    printf("   G    Pure S=Ge^-2G   Slotted S=Ge^-G   Slotted (simulated)\n");
    double loads[] = {0.1, 0.25, 0.5, 0.75, 1.0, 1.5, 2.0};
    for (int i = 0; i < 7; i++) {
        double G = loads[i];
        printf("%5.2f   %13.4f   %15.4f   %19.4f\n", G, G * exp(-2 * G), G * exp(-G),
               simulate_slotted(50, G, 20000));
    }
    printf("\nMaximum: pure ALOHA %.3f at G = 0.5, slotted ALOHA %.3f at G = 1\n",
           0.5 * exp(-1.0), exp(-1.0));
    return 0;
}
