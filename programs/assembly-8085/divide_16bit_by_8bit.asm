; Course: CSC167 Microprocessor
; Unit 4 / Lab 3: Division of a 16-bit number by an 8-bit number
; Repeated subtraction on a 16-bit dividend held in HL; the quotient is kept
; in the 16-bit pair BC so it can exceed 255.
; Run: on an 8085 kit/simulator, dividend at 8050H-8051H (low first), divisor
;      at 8052H; execute from 8000H; quotient at 8053H-8054H, remainder 8055H.
; Sample: 1234H / 10H -> quotient 0123H, remainder 04H

        ORG  8050H
        DW   1234H        ; dividend (4660)
        DB   10H          ; divisor (16)

        ORG  8000H
        LHLD 8050H        ; HL <- dividend
        LDA  8052H
        MOV  E,A          ; E <- divisor
        MVI  D,00H        ; DE = divisor as a 16-bit value
        LXI  B,0000H      ; BC = quotient
LOOP:   MOV  A,L          ; compute HL - DE byte by byte ...
        SUB  E            ; low byte with SUB
        MOV  L,A
        MOV  A,H
        SBB  D            ; high byte with SBB (includes the borrow)
        MOV  H,A
        JC   UNDO         ; borrow out of bit 15 -> we went below zero
        INX  B            ; subtraction succeeded: quotient++
        JMP  LOOP
UNDO:   DAD  D            ; add the divisor back to get the true remainder
        MOV  A,L
        STA  8055H        ; remainder (always < divisor, fits in 8 bits)
        MOV  A,C
        STA  8053H        ; quotient low byte
        MOV  A,B
        STA  8054H        ; quotient high byte
        HLT
