; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - BCD addition using DAA
; Adds two packed-BCD numbers (each byte holds two decimal digits 00-99).
; DAA (Decimal Adjust Accumulator) corrects the binary sum into BCD by adding
; 06H to a nibble that exceeds 9 or produced an auxiliary carry.
; Run: on an 8085 kit/simulator, BCD numbers at 8050H and 8051H, execute from
;      8000H; [8052H]=BCD sum, [8053H]=hundreds digit (carry).
; Sample: 59 + 68 = 127 -> [8052H]=27H [8053H]=01H

        ORG  8050H
        DB   59H, 68H     ; decimal 59 and 68 written as packed BCD

        ORG  8000H
        MVI  C,00H        ; C = hundreds digit
        LDA  8050H        ; A <- first BCD number
        MOV  B,A
        LDA  8051H        ; A <- second BCD number
        ADD  B            ; binary sum: 59H + 68H = C1H (not valid BCD)
        DAA               ; adjust: C1H -> 27H with CY = 1 (i.e. 127)
        JNC  STORE        ; no carry -> sum is below 100
        INR  C            ; carry -> hundreds digit is 1
STORE:  STA  8052H        ; tens and units digits
        MOV  A,C
        STA  8053H        ; hundreds digit
        HLT
