; Course: CSC335 Microprocessor Based Design
; Unit 4: Counter programming - counting external pulses on T0 (P3.4)
; With C/T = 1 the timer counts 1-to-0 transitions on its pin instead of
; machine cycles. Mode 2 with TH0 = 0 counts 0-255; the count is shown on
; P2 (LEDs) continuously. A push button / pulse generator drives P3.4.
; Assembler: sdas8051. Build: sdas8051 -los counter0_pulse_count.asm && sdld -i counter0_pulse_count.rel
; Hardware: pulse source on P3.4 (T0), LEDs on P2.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   TMOD,#0x06      ; Timer 0: C/T = 1 (counter), mode 2 (auto-reload)
        mov   TH0,#0          ; reload with 0 after 255
        mov   TL0,#0          ; start counting from 0
        setb  P3.4            ; make T0 an input
        setb  TR0             ; start counting
show:   mov   P2,TL0          ; display the current count
        jnb   TF0,show        ; no overflow yet
        clr   TF0             ; 256 pulses passed: count wrapped to 0
        cpl   P1.0            ; mark every 256 pulses on P1.0
        sjmp  show
