; Course: CSC487 Embedded Systems Programming
; Lab: GPIO programming - push button toggles an LED (debounced, edge detected)
; A mechanical switch bounces for a few ms, so the press is accepted only if
; the pin is still low after 20 ms, and the LED toggles once per press (the
; program waits for release). A press counter is shown on P2 LEDs.
; Assembler: sdas8051. Build: sdas8051 -los emb_switch_led.asm && sdld -i emb_switch_led.rel
; Hardware: button P3.2 to GND (internal pull-up), LED on P1.0, 8 LEDs on P2.

BUTTON  = P3.2
LED     = P1.0

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   setb  BUTTON          ; input
        clr   LED
        mov   r2,#0           ; press counter
        mov   P2,#0
wait:   jb    BUTTON,wait     ; wait for the pin to go low (pressed)
        acall delay20         ; debounce delay
        jb    BUTTON,wait     ; released already -> it was a bounce/noise
        cpl   LED             ; valid press: toggle the LED
        inc   r2
        mov   P2,r2           ; show the count
release:jnb   BUTTON,release ; wait for release
        acall delay20         ; debounce the release too
        sjmp  wait

delay20:
        mov   r7,#20
d1:     mov   r6,#4
1$:     mov   r5,#114
2$:     djnz  r5,2$
        djnz  r6,1$
        djnz  r7,d1
        ret
