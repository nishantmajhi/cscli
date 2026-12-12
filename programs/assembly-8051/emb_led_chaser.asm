; Course: CSC487 Embedded Systems Programming
; Lab: GPIO programming (LED) - "Knight Rider" LED chaser with speed control
; Eight LEDs on P2 show a light bouncing left and right. A switch on P3.2
; selects fast (pressed) or slow speed: GPIO input and output together.
; Assembler: sdas8051. Build: sdas8051 -los emb_led_chaser.asm && sdld -i emb_led_chaser.rel
; Hardware: LEDs on P2.0-P2.7 (active high, via resistors), push button P3.2 to GND.

SPEED   = P3.2

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   setb  SPEED           ; input pin
        mov   a,#0x01
left:   mov   P2,a
        acall pause
        rl    a               ; move the light left
        cjne  a,#0x80,left    ; until it reaches P2.7
right:  mov   P2,a
        acall pause
        rr    a               ; move the light right
        cjne  a,#0x01,right   ; until it reaches P2.0
        sjmp  left

; pause: 60 ms if the button is pressed, else 200 ms (preserves A)
pause:  mov   r7,#200
        jb    SPEED,d0        ; not pressed: slow
        mov   r7,#60          ; pressed: fast
d0:     mov   r6,#4
1$:     mov   r5,#114
2$:     djnz  r5,2$
        djnz  r6,1$
        djnz  r7,d0
        ret
