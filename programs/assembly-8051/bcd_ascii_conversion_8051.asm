; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Data types and conversions - binary -> decimal -> ASCII
; DIV AB by 10 twice splits a byte (0-255) into hundreds, tens and units;
; ORL #30h turns each digit into ASCII. Also packs and unpacks BCD with SWAP.
; Assembler: sdas8051. Build: sdas8051 -los bcd_ascii_conversion_8051.asm && sdld -i bcd_ascii_conversion_8051.rel
; Result for FDh (253): RAM 40h-42h = 32 35 33 ('2','5','3'); 43h = 53h (packed BCD
;        of the last two digits); unpacking 47h gives 44h = 04, 45h = 07.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   a,#0xFD         ; binary 253
        mov   b,#10
        div   ab              ; A = 25, B = 3 (units)
        mov   r2,b            ; R2 = units
        mov   b,#10
        div   ab              ; A = 2 (hundreds), B = 5 (tens)
        mov   r3,b            ; R3 = tens
        orl   a,#0x30         ; hundreds -> ASCII '2'
        mov   0x40,a
        mov   a,r3
        orl   a,#0x30         ; tens -> '5'
        mov   0x41,a
        mov   a,r2
        orl   a,#0x30         ; units -> '3'
        mov   0x42,a
; ---- pack tens and units into one BCD byte ----
        mov   a,r3            ; A = 05
        swap  a               ; A = 50 (swap the nibbles)
        orl   a,r2            ; A = 53
        mov   0x43,a
; ---- unpack the BCD byte 47h ----
        mov   a,#0x47
        mov   r4,a
        anl   a,#0xF0         ; A = 40
        swap  a               ; A = 04
        mov   0x44,a
        mov   a,r4
        anl   a,#0x0F         ; A = 07
        mov   0x45,a
        sjmp  .
