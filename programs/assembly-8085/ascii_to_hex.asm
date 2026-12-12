; Course: CSC167 Microprocessor
; Unit 4 / Lab: Base conversion - ASCII characters to a hex byte
; Converts two ASCII hex digits (e.g. '3' and 'C') into one byte (3CH):
; subtract 30H, and a further 07H for letters A-F.
; Run: on an 8085 kit/simulator, ASCII codes at 8050H (high) and 8051H (low),
;      execute from 8000H; result at 8060H.
; Sample: 33H ('3'), 43H ('C') -> 3CH

        ORG  8050H
        DB   '3', 'C'     ; the assembler stores 33H, 43H

        ORG  8000H
        LXI  SP,80FFH
        LDA  8050H        ; A <- ASCII high digit
        CALL ASC2NIB      ; A <- 0-15
        RLC               ; move into the high nibble
        RLC
        RLC
        RLC
        MOV  B,A          ; B = high nibble
        LDA  8051H        ; A <- ASCII low digit
        CALL ASC2NIB
        ORA  B            ; combine the two nibbles
        STA  8060H
        HLT

; ASC2NIB: ASCII '0'-'9' or 'A'-'F' in A -> value 0-15 in A.
ASC2NIB:SUI  30H          ; '0'..'9' -> 0..9, 'A'..'F' -> 11H..16H
        CPI  0AH
        RC                ; below 10: it was a decimal digit, return
        SUI  07H          ; letter: 11H..16H -> 0AH..0FH
        RET
