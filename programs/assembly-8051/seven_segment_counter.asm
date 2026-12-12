; Course: CSC335 Microprocessor Based Design
; Unit 4/Lab: 7-segment display - counting 0 to 9 using a lookup table
; Segment codes for a common-cathode display (P1.0 = a ... P1.6 = g, P1.7 = dp)
; are stored in ROM; MOVC A,@A+DPTR converts a digit to its pattern.
; Assembler: sdas8051. Build: sdas8051 -los seven_segment_counter.asm && sdld -i seven_segment_counter.rel
; Hardware: common-cathode 7-segment on P1 (through resistors), 11.0592 MHz.
;           For common anode, complement each code (CPL A before output).

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   dptr,#segtab    ; DPTR -> table of segment codes
        mov   r2,#0           ; R2 = digit 0..9
show:   mov   a,r2
        movc  a,@a+dptr       ; A = pattern for digit R2
        mov   P1,a            ; light the segments
        mov   r7,#4           ; 4 x 250 ms = 1 s
1$:     acall delay250
        djnz  r7,1$
        inc   r2
        cjne  r2,#10,show     ; after 9 ...
        mov   r2,#0           ; ... wrap to 0
        sjmp  show

; delay250: about 250 ms (uses R4, R5, R6)
delay250:
        mov   r4,#250
d1:     mov   r6,#4
2$:     mov   r5,#114
3$:     djnz  r5,3$
        djnz  r6,2$
        djnz  r4,d1
        ret

;            gfedcba patterns:  0     1     2     3     4
segtab: .db   0x3F, 0x06, 0x5B, 0x4F, 0x66
;                               5     6     7     8     9
        .db   0x6D, 0x7D, 0x07, 0x7F, 0x6F
