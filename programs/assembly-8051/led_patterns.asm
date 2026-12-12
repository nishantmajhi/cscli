; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Programming - LED patterns using rotate instructions and a table
; Pattern 1: running light (RL A), pattern 2: ping-pong (RL then RR),
; pattern 3: patterns read from a code-memory table with MOVC A,@A+DPTR.
; Assembler: sdas8051. Build: sdas8051 -los led_patterns.asm && sdld -i led_patterns.rel
; Hardware: 11.0592 MHz, LEDs on P1 (a 1 lights the LED, active-high wiring).

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:
; ---- pattern 1: one LED runs from P1.0 to P1.7, 2 rounds ----
        mov   r3,#16          ; 16 steps = 2 rounds of 8
        mov   a,#0x01         ; start with bit 0 set
run:    mov   P1,a
        acall wait
        rl    a               ; rotate left: 0x01 -> 0x02 -> ... -> 0x80 -> 0x01
        djnz  r3,run
; ---- pattern 2: ping-pong (left then right) ----
        mov   r3,#7
        mov   a,#0x01
left:   mov   P1,a
        acall wait
        rl    a
        djnz  r3,left
        mov   r3,#7
right:  mov   P1,a            ; starts at 0x80
        acall wait
        rr    a               ; rotate right
        djnz  r3,right
; ---- pattern 3: table-driven patterns ----
        mov   dptr,#table     ; DPTR -> pattern table in code memory
        mov   r3,#0           ; R3 = index
tbl:    mov   a,r3
        movc  a,@a+dptr       ; A <- table[index]
        mov   P1,a
        acall wait
        inc   r3
        cjne  r3,#TBLEN,tbl   ; until all entries are shown
        sjmp  main            ; repeat all patterns forever

; wait: about 200 ms (R7 = 200 for delay_ms); preserves A
wait:   mov   r7,#200
wd:     mov   r6,#4
1$:     mov   r5,#114
2$:     djnz  r5,2$
        djnz  r6,1$
        djnz  r7,wd
        ret

table:  .db   0x81, 0x42, 0x24, 0x18  ; outside-in
        .db   0x18, 0x24, 0x42, 0x81  ; inside-out
        .db   0xAA, 0x55, 0xAA, 0x55  ; alternate LEDs
        .db   0x0F, 0xF0, 0xFF, 0x00  ; halves, all on, all off
TBLEN = 16                            ; number of table entries
