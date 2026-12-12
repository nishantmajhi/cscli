; Course: CSC335 Microprocessor Based Design
; Unit 4: Interrupt programming - external interrupt INT0 (edge triggered)
; Each falling edge on P3.2 (push button) calls the ISR at 0003h, which
; increments a counter shown on P1. INT1 (P3.3, vector 0013h) clears it and
; is given HIGH priority with the IP register.
; Assembler: sdas8051. Build: sdas8051 -los external_interrupt_int0.asm && sdld -i external_interrupt_int0.rel
; Hardware: push buttons from P3.2 and P3.3 to ground; LEDs on P1.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0003          ; INT0 vector
        ljmp  int0_isr
        .org  0x0013          ; INT1 vector
        ljmp  int1_isr
        .org  0x0030
main:   mov   SP,#0x5F
        mov   r7,#0           ; R7 = press counter (bank 0)
        mov   P1,#0
        setb  IT0             ; INT0 on falling edge (IT0 = 0 would be low level)
        setb  IT1             ; INT1 on falling edge
        setb  PX1             ; INT1 has high priority
        setb  EX0             ; enable INT0
        setb  EX1             ; enable INT1
        setb  EA              ; global enable
        sjmp  .               ; nothing else to do: wait for interrupts

int0_isr:
        inc   r7              ; count the button press
        mov   P1,r7           ; show it
        reti

int1_isr:
        mov   r7,#0           ; reset the counter
        mov   P1,#0
        reti
