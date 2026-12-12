; Course: CSC167 Microprocessor
; Unit 4 / Lab: Base conversion - packed BCD to binary
; A packed BCD byte holds tens (upper nibble) and units (lower nibble).
; binary = tens x 10 + units, where tens x 10 = tens x 8 + tens x 2.
; Run: on an 8085 kit/simulator, BCD byte at 8050H, execute from 8000H;
;      binary result at 8060H.
; Sample: 72H (BCD for 72) -> 48H

        ORG  8050H
        DB   72H

        ORG  8000H
        LDA  8050H        ; A <- packed BCD
        MOV  E,A          ; save a copy
        ANI  0FH          ; mask off the tens: A = units
        MOV  C,A          ; C <- units
        MOV  A,E
        ANI  0F0H         ; keep only the tens nibble
        RRC               ; shift it down to bits 0-3 ...
        RRC
        RRC
        RRC               ; ... A = tens digit
        MOV  B,A          ; B = tens
        RLC               ; A = tens x 2
        MOV  D,A          ; D = tens x 2
        RLC
        RLC               ; A = tens x 8
        ADD  D            ; A = tens x 8 + tens x 2 = tens x 10
        ADD  C            ; + units
        STA  8060H        ; binary result
        HLT
