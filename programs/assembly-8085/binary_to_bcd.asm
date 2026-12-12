; Course: CSC167 Microprocessor
; Unit 4 / Lab: Base conversion - binary (hex) to BCD
; Converts an 8-bit binary number (00H-FFH = 0-255) into three decimal digits
; by repeatedly subtracting 100 and then 10.
; Run: on an 8085 kit/simulator, binary number at 8050H, execute from 8000H;
;      hundreds digit at 8060H, packed tens+units at 8061H.
; Sample: 0FEH (254) -> [8060H]=02H [8061H]=54H

        ORG  8050H
        DB   0FEH

        ORG  8000H
        LDA  8050H        ; A <- binary number
        MVI  B,00H        ; B = hundreds
HUND:   CPI  100          ; A >= 100 ?
        JC   TENS0        ; no -> go count tens
        SUI  100          ; yes: subtract 100
        INR  B            ;      and count one hundred
        JMP  HUND
TENS0:  MVI  C,00H        ; C = tens
TENS:   CPI  10           ; A >= 10 ?
        JC   PACK
        SUI  10
        INR  C
        JMP  TENS
PACK:   MOV  D,A          ; D = units (0-9)
        MOV  A,C          ; A = tens
        RLC               ; shift the tens digit into the upper nibble
        RLC
        RLC
        RLC
        ORA  D            ; combine: tens in high nibble, units in low nibble
        STA  8061H        ; packed BCD of the last two digits
        MOV  A,B
        STA  8060H        ; hundreds digit
        HLT
