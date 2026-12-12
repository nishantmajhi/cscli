/* Course: CSC487 Embedded Systems Programming
 * Unit 5: Efficient C Programming for ARM - bit manipulation and bit fields
 * Set/clear/toggle/test macros on a simulated memory-mapped GPIO register,
 * read-modify-write of a multi-bit field, and the same register described
 * with a C bit-field struct (and why bit-field layout is compiler-specific).
 * Runs on a PC; on a real MCU the register would be
 * (*(volatile uint32_t *)0x40020014) or similar.
 * Build: gcc -Wall -Wextra -std=c11 emb_bit_manipulation_registers.c -o emb_bit_manipulation_registers
 * Run:   ./emb_bit_manipulation_registers
 */
#include <stdint.h>
#include <stdio.h>

#define BIT(n)            (1u << (n))
#define SET_BIT(r, n)     ((r) |= BIT(n))
#define CLEAR_BIT(r, n)   ((r) &= ~BIT(n))
#define TOGGLE_BIT(r, n)  ((r) ^= BIT(n))
#define TEST_BIT(r, n)    (((r) >> (n)) & 1u)
/* write value v into a field of width w starting at bit pos */
#define FIELD_MASK(pos, w)       (((1u << (w)) - 1u) << (pos))
#define WRITE_FIELD(r, pos, w, v) ((r) = ((r) & ~FIELD_MASK(pos, w)) | (((uint32_t)(v) << (pos)) & FIELD_MASK(pos, w)))
#define READ_FIELD(r, pos, w)     (((r) & FIELD_MASK(pos, w)) >> (pos))

/* "volatile" tells the compiler every access really happens (hardware may change it) */
static volatile uint32_t GPIO_ODR;      /* simulated output data register */
static volatile uint32_t TIMER_CTRL;    /* simulated control register */

/* the same control register as a bit-field struct */
struct timer_ctrl_bits {
    uint32_t enable    : 1;   /* bit 0 */
    uint32_t irq_en    : 1;   /* bit 1 */
    uint32_t mode      : 2;   /* bits 2-3 */
    uint32_t prescaler : 8;   /* bits 4-11 */
    uint32_t reserved  : 20;
};

static void show(const char *label, uint32_t v) {
    printf("%-28s 0x%08X  ", label, (unsigned)v);
    for (int b = 15; b >= 0; b--) putchar(TEST_BIT(v, b) ? '1' : '0');
    printf(" (bits 15..0)\n");
}

int main(void) {
    GPIO_ODR = 0;
    SET_BIT(GPIO_ODR, 5);       show("set bit 5 (LED on)", GPIO_ODR);
    SET_BIT(GPIO_ODR, 0);       show("set bit 0", GPIO_ODR);
    TOGGLE_BIT(GPIO_ODR, 5);    show("toggle bit 5", GPIO_ODR);
    CLEAR_BIT(GPIO_ODR, 0);     show("clear bit 0", GPIO_ODR);
    GPIO_ODR |= BIT(3) | BIT(7);show("set bits 3 and 7 at once", GPIO_ODR);
    printf("bit 7 is %u, bit 6 is %u\n\n", TEST_BIT(GPIO_ODR, 7), TEST_BIT(GPIO_ODR, 6));

    TIMER_CTRL = 0;
    WRITE_FIELD(TIMER_CTRL, 4, 8, 99);   /* prescaler = 99 */
    WRITE_FIELD(TIMER_CTRL, 2, 2, 2);    /* mode = 2 */
    SET_BIT(TIMER_CTRL, 0);              /* enable */
    show("TIMER_CTRL via masks", TIMER_CTRL);
    printf("prescaler field reads back %u, mode %u\n", READ_FIELD(TIMER_CTRL, 4, 8), READ_FIELD(TIMER_CTRL, 2, 2));

    union { struct timer_ctrl_bits bits; uint32_t word; } reg = {.word = 0};
    reg.bits.enable = 1;
    reg.bits.mode = 2;
    reg.bits.prescaler = 99;
    show("same value via bit-fields", reg.word);
    printf("(matches only because GCC allocates bit-fields from bit 0 upward;\n"
           " the C standard leaves this to the compiler, so drivers usually use masks)\n");

    /* common tricks */
    uint32_t x = 40;
    printf("\nIs %u a power of two? %s\n", (unsigned)x, (x & (x - 1)) == 0 ? "yes" : "no");
    printf("Lowest set bit of %u = 0x%X\n", (unsigned)x, (unsigned)(x & -x));
    int count = 0;
    for (uint32_t v = 0xF0F0; v; v &= v - 1) count++;   /* clears one set bit per step */
    printf("Number of 1 bits in 0xF0F0 = %d\n", count);
    printf("x * 8 as shift: %u, x / 4 as shift: %u\n", (unsigned)(x << 3), (unsigned)(x >> 2));
    return 0;
}
