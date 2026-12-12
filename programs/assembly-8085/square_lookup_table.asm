; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - square of a number using a lookup table
; A table holds the squares of 0-15 (in BCD-free binary). The number is used as
; an offset added to the table's base address: address = TABLE + n.
; Run: on an 8085 kit/simulator, number (00H-0FH) at 8050H, execute from 8000H;
;      the square is stored at 8060H.
; Sample: 0CH (12) -> 90H (144)

        ORG  8050H
        DB   0CH          ; n

        ORG  8100H        ; the lookup table: squares of 0..15
TABLE:  DB   0, 1, 4, 9, 16, 25, 36, 49
        DB   64, 81, 100, 121, 144, 169, 196, 225

        ORG  8000H
        LDA  8050H        ; A <- n
        ANI  0FH          ; make sure n is within 0-15 (table size)
        LXI  H,TABLE      ; HL -> start of the table (8100H)
        ADD  L            ; L + n (the table does not cross a page boundary)
        MOV  L,A          ; HL -> TABLE + n
        MOV  A,M          ; A <- n squared, read from the table
        STA  8060H
        HLT
