; Course: CSC335 Microprocessor Based Design
; Unit 4/Lab: multiplexed 4-digit 7-segment display (0000 to 9999 counter)
; All digits share the segment lines on P1; P2.0-P2.3 select one digit at a
; time. Each digit is lit for ~2 ms in turn, fast enough that the eye sees
; all four at once (persistence of vision). The count is kept in BCD.
; Assembler: sdas8051. Build: sdas8051 -los seven_segment_multiplex.asm && sdld -i seven_segment_multiplex.rel
; Hardware: 4 common-cathode digits, segments on P1, digit commons driven
;           by transistors from P2.0 (units) .. P2.3 (thousands), active high.

CNT_LO  = 0x30                ; tens:units (packed BCD)
CNT_HI  = 0x31                ; thousands:hundreds (packed BCD)

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   CNT_LO,#0
        mov   CNT_HI,#0
        mov   dptr,#segtab
count:  mov   r3,#50          ; refresh 50 times (~0.4 s) per count
refresh:
        mov   a,CNT_LO
        anl   a,#0x0F         ; units digit
        mov   r2,#0x01        ; select digit 0 (P2.0)
        acall digit
        mov   a,CNT_LO
        swap  a
        anl   a,#0x0F         ; tens digit
        mov   r2,#0x02
        acall digit
        mov   a,CNT_HI
        anl   a,#0x0F         ; hundreds
        mov   r2,#0x04
        acall digit
        mov   a,CNT_HI
        swap  a
        anl   a,#0x0F         ; thousands
        mov   r2,#0x08
        acall digit
        djnz  r3,refresh
; ---- BCD increment of the 4-digit count ----
        mov   a,CNT_LO
        add   a,#1
        da    a               ; decimal adjust (99 + 1 -> 00 with CY = 1)
        mov   CNT_LO,a
        mov   a,CNT_HI
        addc  a,#0            ; propagate the decimal carry
        da    a
        mov   CNT_HI,a
        sjmp  count

; digit: shows digit A (0-9) on the position selected by R2 for ~2 ms
digit:  movc  a,@a+dptr       ; digit -> segment pattern
        mov   P2,#0           ; blank all digits first (avoids ghosting)
        mov   P1,a            ; put the segments out
        mov   P2,r2           ; switch this digit on
        mov   r6,#8           ; ~2 ms delay
1$:     mov   r5,#114
2$:     djnz  r5,2$
        djnz  r6,1$
        ret

segtab: .db   0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x6F
