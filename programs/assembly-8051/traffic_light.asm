; Course: CSC335 Microprocessor Based Design
; Unit 1/4: designing a microcontroller system - four-way traffic light controller
; A table-driven state machine: each state has a light pattern for P1 and a
; duration in seconds. North-South and East-West roads alternate:
;   NS green 10 s, NS yellow 3 s, EW green 10 s, EW yellow 3 s, repeat.
; Assembler: sdas8051. Build: sdas8051 -los traffic_light.asm && sdld -i traffic_light.rel
; Hardware: LEDs (active high) on P1: P1.0 NS-red, P1.1 NS-yellow, P1.2 NS-green,
;           P1.3 EW-red, P1.4 EW-yellow, P1.5 EW-green; 11.0592 MHz.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   TMOD,#0x01      ; Timer 0 mode 1 for the 50 ms time base
        mov   dptr,#states
restart:
        mov   r2,#0           ; R2 = offset of the current state (2 bytes each)
state:  mov   a,r2
        movc  a,@a+dptr       ; first byte: light pattern
        mov   P1,a
        mov   a,r2
        inc   a
        movc  a,@a+dptr       ; second byte: duration in seconds
        mov   r3,a
1$:     acall one_sec
        djnz  r3,1$           ; hold this state
        inc   r2
        inc   r2              ; next state
        cjne  r2,#8,state     ; 4 states x 2 bytes
        sjmp  restart

; one_sec: 20 x 50 ms with Timer 0
one_sec:
        mov   r7,#20
2$:     mov   TH0,#>(65536-46083)
        mov   TL0,#<(65536-46083)
        setb  TR0
        jnb   TF0,.
        clr   TR0
        clr   TF0
        djnz  r7,2$
        ret

;             pattern       seconds
states: .db   0b00001100,   10      ; NS green  + EW red
        .db   0b00001010,   3       ; NS yellow + EW red
        .db   0b00100001,   10      ; EW green  + NS red
        .db   0b00010001,   3       ; EW yellow + NS red
