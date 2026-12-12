; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Instructions - arithmetic: ADD, ADDC, SUBB, MUL, DIV, DA
; Results are left in internal RAM 40h-4Ah for inspection in a simulator.
; Assembler: sdas8051. Build: sdas8051 -los arithmetic_8051.asm
; Expected RAM: 40h=23 41h=01 | 42h=6D 43h=51 44h=01 | 45h=EB 46h=01 |
;               47h=4E 48h=20 (200x100=4E20h) | 49h=14 4Ah=0A | 4Bh=27 4Ch=01

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:
; ---- 8-bit addition with carry: 9Ah + 89h = 123h ----
        mov   a,#0x9A
        add   a,#0x89         ; A = 23h, CY = 1
        mov   0x40,a
        clr   a
        addc  a,#0            ; A = 0 + 0 + CY = 1
        mov   0x41,a
; ---- 16-bit addition: 9A78h + B6F5h = 1516Dh ----
        mov   a,#0x78         ; low bytes first
        add   a,#0xF5
        mov   0x42,a          ; 6Dh
        mov   a,#0x9A         ; then high bytes with carry
        addc  a,#0xB6
        mov   0x43,a          ; 51h
        clr   a
        addc  a,#0
        mov   0x44,a          ; final carry 01h
; ---- subtraction: SUBB always subtracts the carry too, so clear it ----
        clr   c
        mov   a,#0x35
        subb  a,#0x4A         ; 35h - 4Ah = EBh with borrow (CY = 1)
        mov   0x45,a
        clr   a
        addc  a,#0            ; save the borrow
        mov   0x46,a
; ---- multiplication: A x B -> B (high) : A (low) ----
        mov   a,#200
        mov   b,#100
        mul   ab              ; 20000 = 4E20h -> B = 4Eh, A = 20h
        mov   0x48,a
        mov   0x47,b
; ---- division: A / B -> A quotient, B remainder ----
        mov   a,#250
        mov   b,#12
        div   ab              ; A = 20 (14h), B = 10 (0Ah)
        mov   0x49,a
        mov   0x4A,b
; ---- BCD addition with DA A: 59 + 68 = 127 ----
        mov   a,#0x59
        add   a,#0x68         ; binary C1h
        da    a               ; decimal adjust -> 27h, CY = 1
        mov   0x4B,a
        clr   a
        addc  a,#0
        mov   0x4C,a          ; hundreds digit
        sjmp  .
