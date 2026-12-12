; Course: CSC167 Microprocessor
; Unit 4 / Lab 3: Division by repeated subtraction
; Divides an 8-bit dividend by an 8-bit divisor: subtract the divisor while
; the remainder is still >= divisor, counting the subtractions (quotient).
; Run: on an 8085 kit/simulator, dividend at 8050H, divisor at 8051H (must be
;      non-zero), execute from 8000H; quotient at 8052H, remainder at 8053H.
; Sample: 0FAH / 0CH (250 / 12) -> [8052H]=14H (20) [8053H]=0AH (10)

        ORG  8050H
        DB   0FAH, 0CH    ; dividend = 250, divisor = 12

        ORG  8000H
        LDA  8051H
        MOV  B,A          ; B <- divisor
        LDA  8050H        ; A <- dividend (becomes the remainder)
        MVI  C,00H        ; C <- quotient = 0
AGAIN:  CMP  B            ; compare remainder with divisor (A - B, flags only)
        JC   DONE         ; remainder < divisor -> stop
        SUB  B            ; remainder <- remainder - divisor
        INR  C            ; quotient <- quotient + 1
        JMP  AGAIN        ; repeat-until structure
DONE:   STA  8053H        ; store remainder
        MOV  A,C
        STA  8052H        ; store quotient
        HLT
