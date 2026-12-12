; Course: CSC335 Microprocessor Based Design
; Unit 4: Interrupt programming - Timer 0 interrupt (1 second blink)
; Timer 0 overflows every 50 ms and calls the ISR at vector 000Bh; the ISR
; reloads the timer and counts 20 interrupts = 1 s, then toggles P1.0.
; Meanwhile the main program is free: it copies switches P2 to LEDs on P0.
; Assembler: sdas8051. Build: sdas8051 -los timer_interrupt_blink.asm && sdld -i timer_interrupt_blink.rel
; Hardware: 11.0592 MHz; LED on P1.0; switches on P2; LEDs on P0 (pull-ups).

COUNT   = 65536-46083         ; 50 ms
TICKS   = 0x30                ; RAM byte counting 50 ms ticks

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x000B          ; Timer 0 interrupt vector
        ljmp  t0_isr
        .org  0x0030
main:   mov   SP,#0x5F        ; move the stack above the register banks/bit area
        mov   TMOD,#0x01      ; Timer 0, mode 1
        mov   TH0,#>COUNT
        mov   TL0,#<COUNT
        mov   TICKS,#20
        setb  ET0             ; enable the Timer 0 interrupt
        setb  EA              ; global interrupt enable
        setb  TR0             ; start the timer
        mov   P2,#0xFF        ; P2 as input
loop:   mov   P0,P2           ; main task runs while the timer works
        sjmp  loop

; Timer 0 ISR: TF0 is cleared automatically by hardware when vectoring.
t0_isr: mov   TH0,#>COUNT     ; mode 1 has no auto-reload: reload now
        mov   TL0,#<COUNT
        djnz  TICKS,1$        ; not yet 20 ticks
        mov   TICKS,#20
        cpl   P1.0            ; one second elapsed
1$:     reti                  ; return and re-enable this interrupt level
