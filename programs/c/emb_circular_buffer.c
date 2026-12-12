/* Course: CSC487 Embedded Systems Programming
 * Unit 7: Firmware - ISR-safe circular (ring) buffer
 * The classic single-producer / single-consumer queue between an interrupt
 * handler (e.g. UART receive) and the main loop: power-of-two size so the
 * index wraps with a mask, the head is written only by the producer and the
 * tail only by the consumer, so no lock is needed. Here a simulated ISR
 * pushes bytes and main pops them.
 * Build: gcc -Wall -Wextra -std=c11 emb_circular_buffer.c -o emb_circular_buffer
 * Run:   ./emb_circular_buffer
 */
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define RB_SIZE 8                       /* must be a power of two */
#define RB_MASK (RB_SIZE - 1)

struct ring {
    volatile uint8_t buf[RB_SIZE];
    volatile uint32_t head;            /* next write position (producer only) */
    volatile uint32_t tail;            /* next read position (consumer only) */
    uint32_t dropped;
};

static int rb_put(struct ring *r, uint8_t byte) {      /* called from the ISR */
    if (r->head - r->tail == RB_SIZE) { r->dropped++; return 0; }   /* full */
    r->buf[r->head & RB_MASK] = byte;
    r->head++;                         /* publish after the data is written */
    return 1;
}

static int rb_get(struct ring *r, uint8_t *byte) {     /* called from main */
    if (r->head == r->tail) return 0;  /* empty */
    *byte = r->buf[r->tail & RB_MASK];
    r->tail++;
    return 1;
}

static uint32_t rb_count(const struct ring *r) { return r->head - r->tail; }

/* pretend the UART receive interrupt fired for each character */
static void fake_uart_isr(struct ring *r, const char *s) {
    for (; *s; s++) rb_put(r, (uint8_t)*s);
}

int main(void) {
    struct ring rx;
    memset(&rx, 0, sizeof rx);

    fake_uart_isr(&rx, "HELLO");
    printf("after ISR burst 1: %u bytes queued\n", (unsigned)rb_count(&rx));
    uint8_t c;
    printf("main reads: ");
    for (int i = 0; i < 3 && rb_get(&rx, &c); i++) putchar(c);
    printf("\n");

    fake_uart_isr(&rx, "WORLD!!");     /* 2 left + 7 new = 9 > 8: one byte dropped */
    printf("after ISR burst 2: %u queued, %u dropped (buffer full)\n",
           (unsigned)rb_count(&rx), (unsigned)rx.dropped);
    printf("main reads: ");
    while (rb_get(&rx, &c)) putchar(c);
    printf("\nindices keep counting up (head=%u tail=%u); only (index & mask) is used,\n"
           "so unsigned wrap-around at 2^32 is harmless.\n", (unsigned)rx.head, (unsigned)rx.tail);
    return 0;
}
