; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - count 1s and 0s in a byte
; Rotates the byte 8 times; each rotation puts one bit in CY to be counted.
; Run: on an 8085 kit/simulator, byte at 8050H, execute from 8000H; number of
;      1s at 8060H and number of 0s at 8061H.
; Sample: 0B5H (1011 0101) -> ones=5, zeros=3

        ORG  8050H
        DB   0B5H

        ORG  8000H
        LDA  8050H        ; A <- byte
        MVI  B,08H        ; 8 bits to examine
        MVI  C,00H        ; C = count of 1s
LOOP:   RLC               ; MSB -> CY (and back into bit 0)
        JNC  ZEROBIT
        INR  C            ; this bit was 1
ZEROBIT:DCR  B
        JNZ  LOOP
        MOV  A,C
        STA  8060H        ; ones
        MVI  A,08H
        SUB  C            ; zeros = 8 - ones
        STA  8061H
        HLT
