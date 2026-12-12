; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Single-bit operations and the bit-addressable RAM (20h-2Fh)
; SETB/CLR/CPL on bits, MOV C,bit, logic on the carry (ANL/ORL C,bit and
; C,/bit), and JB/JNB/JBC branches. Implements Y = (A AND B) OR (NOT C_in)
; on port pins: inputs P2.0, P2.1, P2.2 -> output P1.0 (a logic gate in software).
; Assembler: sdas8051. Build: sdas8051 -los bit_manipulation.asm
; Hardware: switches on P2.0-P2.2, LED on P1.0; P1.7 toggles each pass.

IN_A    = P2.0
IN_B    = P2.1
IN_C    = P2.2
OUT_Y   = P1.0
FLAG    = 0x00                ; bit 00h = bit 0 of RAM byte 20h

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   P2,#0xFF        ; P2 as input
        mov   0x20,#0     ; clear bit-addressable byte 20h (bits 00h-07h)
loop:   mov   c,IN_A          ; C = A
        anl   c,IN_B          ; C = A AND B
        orl   c,/IN_C         ; C = (A AND B) OR (NOT C_in)  ('/' = complement)
        mov   OUT_Y,c         ; output the result
        cpl   P1.7            ; toggle a "heartbeat" pin
        setb  FLAG            ; set a software flag bit
        jbc   FLAG,cleared    ; jump if bit set, and clear it at the same time
        sjmp  loop            ; (never reached: FLAG was set)
cleared:
        mov   a,#0x81
        jb    ACC.7,msb1      ; test bit 7 of the accumulator
        sjmp  loop
msb1:   clr   ACC.0           ; A = 80h now: individual bits of A are addressable
        sjmp  loop
