; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - counting even and odd numbers
; A number is odd when bit 0 is 1. RRC moves bit 0 into CY so we can test it
; with JC/JNC (ANI 01H would work just as well).
; Run: on an 8085 kit/simulator, N at 8050H, data from 8051H; execute from
;      8000H; even count at 8060H, odd count at 8061H.
; Sample: 12 07 35 40 99 0A 1C -> even=4, odd=3

        ORG  8050H
        DB   07H
        DB   12H, 07H, 35H, 40H, 99H, 0AH, 1CH

        ORG  8000H
        LXI  H,8050H
        MOV  C,M          ; C <- N
        MVI  D,00H        ; D = even counter
        MVI  E,00H        ; E = odd counter
LOOP:   INX  H            ; HL -> next element
        MOV  A,M          ; A <- element
        RRC               ; bit 0 -> CY
        JC   ODD          ; CY = 1 -> odd
        INR  D            ; even
        JMP  NEXT
ODD:    INR  E            ; odd
NEXT:   DCR  C
        JNZ  LOOP
        MOV  A,D
        STA  8060H        ; even count
        MOV  A,E
        STA  8061H        ; odd count
        HLT
