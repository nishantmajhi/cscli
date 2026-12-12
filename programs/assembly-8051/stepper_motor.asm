; Course: CSC335 Microprocessor Based Design
; Unit 2: Actuators - unipolar stepper motor control (full step and half step)
; Coil patterns on P2.0-P2.3 (through a ULN2003 driver) are stepped from a
; table. P1.0 selects direction (1 = clockwise), P1.1 selects mode
; (1 = full step: 4 patterns, 0 = half step: 8 patterns, finer movement).
; Assembler: sdas8051. Build: sdas8051 -los stepper_motor.asm && sdld -i stepper_motor.rel
; Hardware: ULN2003 inputs on P2.0-P2.3, motor coils A,B,C,D on its outputs;
;           switches on P1.0 (direction) and P1.1 (mode).

DIR     = P1.0
MODE    = P1.1

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   setb  DIR             ; switch pins as inputs
        setb  MODE
        mov   r2,#0           ; R2 = current step index
step:   jb    MODE,full
; ---- half step: 8 entries ----
        mov   dptr,#halftab
        mov   r3,#8           ; table length
        sjmp  move
full:   mov   dptr,#fulltab
        mov   r3,#4
move:   jb    DIR,cw
        dec   r2              ; anticlockwise: previous entry
        cjne  r2,#0xFF,wrap
        mov   a,r3
        dec   a
        mov   r2,a            ; wrapped below 0 -> last entry
        sjmp  out
cw:     inc   r2              ; clockwise: next entry
wrap:   mov   a,r2
        clr   c
        subb  a,r3            ; index >= length ?
        jc    out
        mov   r2,#0           ; wrap to the first entry
out:    mov   a,r2
        movc  a,@a+dptr       ; coil pattern
        mov   P2,a            ; energise the coils
        mov   r7,#10          ; 10 ms per step sets the speed
        acall delay_ms
        sjmp  step

delay_ms:
        mov   r6,#4
1$:     mov   r5,#114
2$:     djnz  r5,2$
        djnz  r6,1$
        djnz  r7,delay_ms
        ret

;                coils DCBA
fulltab: .db  0x09, 0x0C, 0x06, 0x03            ; two coils on at a time (more torque)
halftab: .db  0x08, 0x0C, 0x04, 0x06, 0x02, 0x03, 0x01, 0x09
