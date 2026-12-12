; Course: CSC335 Microprocessor Based Design
; Unit 4/Lab: interfacing a 4x4 matrix keypad (row scanning) with 7-segment output
; Rows P1.0-P1.3 are outputs, columns P1.4-P1.7 are inputs with pull-ups.
; One row at a time is driven low; a column reading 0 shows the pressed key.
; The key value 0-F is shown on a 7-segment display on P2. Includes debounce.
; Assembler: sdas8051. Build: sdas8051 -los keypad_4x4_scan.asm && sdld -i keypad_4x4_scan.rel
; Hardware: keypad on P1 (rows low nibble, columns high nibble), common-cathode
;           7-segment on P2; key layout   1 2 3 A / 4 5 6 B / 7 8 9 C / E 0 F D

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   P2,#0x40        ; show '-' until a key is pressed
wait_up:
        mov   P1,#0xF0        ; all rows low, columns high (inputs)
        mov   a,P1
        anl   a,#0xF0
        cjne  a,#0xF0,wait_up ; wait until every key is released
wait_dn:
        acall delay20         ; debounce / poll interval
        mov   a,P1
        anl   a,#0xF0
        cjne  a,#0xF0,pressed ; some column went low
        sjmp  wait_dn
pressed:
        acall delay20         ; debounce: check again after 20 ms
        mov   a,P1
        anl   a,#0xF0
        cjne  a,#0xF0,scan
        sjmp  wait_dn         ; it was noise
; ---- find the row: drive one row low at a time ----
scan:   mov   r2,#0           ; R2 = row number x 4 (index of the row's first key)
        mov   r3,#0xFE        ; row pattern: 1111 1110 = row 0 low
nextrow:
        mov   P1,r3           ; also keeps columns (upper nibble) high
        mov   a,P1
        anl   a,#0xF0
        cjne  a,#0xF0,findcol ; a column is low in this row
        mov   a,r3
        rl    a               ; next row low: FE -> FD -> FB -> F7
        mov   r3,a
        mov   a,r2
        add   a,#4
        mov   r2,a
        cjne  r2,#16,nextrow
        sjmp  wait_up         ; key released during the scan
; ---- find the column: rotate until the 0 bit falls into the carry ----
findcol:
        swap  a               ; columns now in the low nibble
1$:     rrc   a               ; bit 0 -> CY
        jnc   2$              ; CY = 0 -> this column
        inc   r2              ; next key in the row
        sjmp  1$
2$:     mov   a,r2            ; A = key index 0..15
        mov   dptr,#keymap
        movc  a,@a+dptr       ; index -> key value (0-F)
        mov   dptr,#seg
        movc  a,@a+dptr       ; value -> 7-segment pattern
        mov   P2,a
        sjmp  wait_up

; delay20: about 20 ms
delay20:
        mov   r7,#20
d1:     mov   r6,#4
3$:     mov   r5,#114
4$:     djnz  r5,4$
        djnz  r6,3$
        djnz  r7,d1
        ret

keymap: .db   0x1, 0x2, 0x3, 0xA      ; row 0
        .db   0x4, 0x5, 0x6, 0xB      ; row 1
        .db   0x7, 0x8, 0x9, 0xC      ; row 2
        .db   0xE, 0x0, 0xF, 0xD      ; row 3
;             0     1     2     3     4     5     6     7
seg:    .db   0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07
;             8     9     A     b     C     d     E     F
        .db   0x7F, 0x6F, 0x77, 0x7C, 0x39, 0x5E, 0x79, 0x71
