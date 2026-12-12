; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - 16-bit subtraction with borrow
; Computes N1 - N2 for 16-bit numbers using SUB for the low bytes and SBB
; (subtract with borrow) for the high bytes.
; Run: on an 8085 kit/simulator, N1 at 8050H-8051H, N2 at 8052H-8053H (low
;      byte first); execute from 8000H; result at 8054H-8055H, borrow at 8056H.
; Sample: 5A42H - 2B67H = 2EDBH -> [8054H]=DBH [8055H]=2EH [8056H]=00H

        ORG  8050H
        DW   5A42H        ; N1 (DW stores low byte first)
        DW   2B67H        ; N2

        ORG  8000H
        LHLD 8050H        ; HL <- N1 (L = low, H = high)
        XCHG              ; DE <- N1
        LHLD 8052H        ; HL <- N2
        MOV  A,E          ; A <- low byte of N1
        SUB  L            ; A <- low(N1) - low(N2), CY = borrow
        STA  8054H        ; store low byte of the result
        MOV  A,D          ; A <- high byte of N1 (MOV keeps CY)
        SBB  H            ; A <- high(N1) - high(N2) - borrow
        STA  8055H        ; store high byte of the result
        MVI  A,00H
        ACI  00H          ; A <- final borrow (CY)
        STA  8056H
        HLT
