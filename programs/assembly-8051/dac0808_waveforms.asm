; Course: CSC335 Microprocessor Based Design
; Unit 2: Digital to analog conversion - DAC0808 square, triangle and sawtooth
; The byte on P1 sets the DAC output current (converted to voltage by an
; op-amp): 00h = 0 V ... FFh = full scale. Switches on P2.0/P2.1 choose:
;   00 = sawtooth (count up, wrap), 01 = triangle (up then down),
;   10 = square (00h / FFh alternately), 11 = staircase (steps of 33h).
; Assembler: sdas8051. Build: sdas8051 -los dac0808_waveforms.asm && sdld -i dac0808_waveforms.rel
; Hardware: DAC0808 D0-D7 (A8..A1) = P1, op-amp I-to-V converter, scope on
;           the op-amp output; selection switches on P2.0, P2.1.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   P2,#0xFF        ; P2 as input
select: mov   a,P2
        anl   a,#0x03         ; keep the two selection bits
        jz    saw             ; 00
        cjne  a,#0x01,1$
        sjmp  tri             ; 01
1$:     cjne  a,#0x02,stair   ; 11 -> staircase
                              ; 10 -> square (falls through)
; ---- square wave: 00h and FFh with equal delays ----
square: mov   P1,#0x00
        acall halfp
        mov   P1,#0xFF
        acall halfp
        sjmp  select
; ---- sawtooth: 00h, 01h, ... FFh, then jump back to 00h ----
saw:    clr   a
2$:     mov   P1,a
        inc   a
        jnz   2$              ; 256 steps per period
        sjmp  select
; ---- triangle: up 00h..FFh then down FFh..00h ----
tri:    clr   a
3$:     mov   P1,a
        inc   a
        cjne  a,#0xFF,3$      ; rising edge
4$:     mov   P1,a
        dec   a
        jnz   4$              ; falling edge
        sjmp  select
; ---- staircase: 6 levels 00, 33, 66, 99, CC, FF ----
stair:  clr   a
5$:     mov   P1,a
        acall halfp           ; hold each step
        add   a,#0x33
        jnc   5$              ; after FFh the next add overflows -> restart
        sjmp  select

; halfp: about 1 ms hold time (preserves A)
halfp:  mov   r6,#4
6$:     mov   r5,#114
7$:     djnz  r5,7$
        djnz  r6,6$
        ret
