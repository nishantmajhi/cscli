; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - 8-bit addition with carry
; Adds two 8-bit numbers; the sum goes to 8052H and the carry (00 or 01) to 8053H.
; Run: on an 8085 kit/simulator store the numbers at 8050H and 8051H, execute
;      from 8000H, then examine 8052H-8053H.
; Sample: 9AH + 89H = 123H -> [8052H]=23H, [8053H]=01H

        ORG  8050H
        DB   9AH, 89H     ; the two numbers to add (change as you like)

        ORG  8000H
        MVI  C,00H        ; C will count the carry, start at 0
        LDA  8050H        ; A <- first number
        MOV  B,A          ; keep it in B
        LDA  8051H        ; A <- second number
        ADD  B            ; A <- A + B, CY = 1 if the result exceeds FFH
        JNC  SKIP         ; no carry? then C stays 0
        INR  C            ; carry occurred: C = 01H
SKIP:   STA  8052H        ; store the low 8 bits of the sum
        MOV  A,C          ; A <- carry
        STA  8053H        ; store the carry
        HLT
