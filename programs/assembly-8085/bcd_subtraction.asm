; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - BCD subtraction (10's complement)
; DAA works only after addition, so X - Y is done as X + (100 - Y):
; 99H - Y gives the 9's complement, +1 gives the 10's complement, then ADD/DAA.
; Run: on an 8085 kit/simulator, BCD X at 8050H, BCD Y at 8051H (X >= Y),
;      execute from 8000H; BCD difference at 8060H.
; Sample: 72 - 38 = 34 -> [8060H]=34H

        ORG  8050H
        DB   72H, 38H     ; X, Y in packed BCD

        ORG  8000H
        LDA  8051H        ; A <- Y
        MOV  B,A
        MVI  A,99H
        SUB  B            ; A = 99 - Y   (9's complement, never borrows)
        INR  A            ; A = 100 - Y in binary ...
        DAA               ; ... adjusted to BCD (10's complement of Y)
        MOV  B,A
        LDA  8050H        ; A <- X
        ADD  B            ; X + (100 - Y)
        DAA               ; BCD adjust; the carry (= the extra 100) is ignored
        STA  8060H
        HLT
