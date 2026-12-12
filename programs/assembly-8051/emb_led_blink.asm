; Course: CSC487 Embedded Systems Programming
; Lab: GPIO programming (LED) in assembly - blink one LED with a timer delay
; GPIO pin P1.0 is driven with single-bit instructions (SETB/CLR/CPL), and
; the delay uses hardware Timer 0 rather than counting instructions, so the
; timing does not depend on the code. LED: 1 s on, 1 s off.
; Assembler: sdas8051 (Keil A51 users: write 0x.. as ..H and labels as usual).
; Build: sdas8051 -los emb_led_blink.asm && sdld -i emb_led_blink.rel (load .ihx in Proteus)
; Hardware: AT89C51 at 11.0592 MHz, LED + 330 ohm from P1.0 to GND (active high).

LED     = P1.0

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   TMOD,#0x01      ; Timer 0 in 16-bit mode
loop:   setb  LED             ; GPIO high -> LED on
        acall delay_1s
        clr   LED             ; GPIO low -> LED off
        acall delay_1s
        sjmp  loop

; delay_1s: 20 x 50 ms (Timer 0 reload 4BFDh at 11.0592 MHz)
delay_1s:
        mov   r7,#20
1$:     mov   TH0,#0x4B
        mov   TL0,#0xFD
        setb  TR0             ; start
        jnb   TF0,.           ; wait for overflow
        clr   TR0             ; stop
        clr   TF0             ; clear the flag
        djnz  r7,1$
        ret
