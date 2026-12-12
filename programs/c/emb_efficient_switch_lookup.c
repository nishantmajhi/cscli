/* Course: CSC487 Embedded Systems Programming
 * Unit 6: Writing and optimizing code - efficient switches and lookup tables
 * A dense switch compiles to a jump table; replacing it with a const data
 * table (stored in flash) or a function-pointer table removes branches
 * altogether. Example: decoding a 7-segment pattern and dispatching
 * commands of a tiny protocol.
 * Build: gcc -Wall -Wextra -std=c11 -O2 emb_efficient_switch_lookup.c -o emb_efficient_switch_lookup
 * Run:   ./emb_efficient_switch_lookup
 */
#include <stdint.h>
#include <stdio.h>

/* version 1: switch */
static uint8_t seg_switch(unsigned d) {
    switch (d) {
    case 0: return 0x3F; case 1: return 0x06; case 2: return 0x5B; case 3: return 0x4F;
    case 4: return 0x66; case 5: return 0x6D; case 6: return 0x7D; case 7: return 0x07;
    case 8: return 0x7F; case 9: return 0x6F; default: return 0x00;
    }
}

/* version 2: table lookup ("const" puts it in flash/ROM on an MCU) */
static const uint8_t SEG_TABLE[10] = {0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x6F};
static uint8_t seg_table(unsigned d) { return d < 10 ? SEG_TABLE[d] : 0x00; }

/* command dispatch with a table of function pointers */
static int led = 0, speed = 1;
static void cmd_led_on(void)  { led = 1; printf("  LED on\n"); }
static void cmd_led_off(void) { led = 0; printf("  LED off\n"); }
static void cmd_faster(void)  { speed *= 2; printf("  speed %d\n", speed); }
static void cmd_status(void)  { printf("  status: led=%d speed=%d\n", led, speed); }
static void (*const handlers[])(void) = {cmd_led_on, cmd_led_off, cmd_faster, cmd_status};
#define NCMD (sizeof handlers / sizeof handlers[0])

int main(void) {
    printf("digit  switch  table\n");
    for (unsigned d = 0; d < 10; d++)
        printf("%5u   0x%02X    0x%02X\n", d, seg_switch(d), seg_table(d));

    uint8_t received[] = {0, 2, 2, 3, 7, 1, 3};
    printf("\nDispatching commands:\n");
    for (unsigned i = 0; i < sizeof received; i++) {
        if (received[i] < NCMD) handlers[received[i]]();   /* bounds check first! */
        else printf("  unknown command %u ignored\n", received[i]);
    }
    return 0;
}
