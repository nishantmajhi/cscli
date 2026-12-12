; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - multiple If-Then (else-if ladder)
; Classifies a mark (0-100) into a division code:
;   IF mark >= 80 -> 'D' (distinction)   ELSE IF mark >= 60 -> '1' (first)
;   ELSE IF mark >= 45 -> '2' (second)    ELSE IF mark >= 32 -> 'P' (pass)
;   ELSE 'F' (fail)
; Run: on an 8085 kit/simulator, mark (binary) at 8050H, execute from 8000H;
;      the ASCII grade code is stored at 8060H.
; Sample: 41H (65) -> 31H ('1')

        ORG  8050H
        DB   65           ; mark in decimal (assembler converts to 41H)

        ORG  8000H
        LDA  8050H        ; A <- mark
        CPI  80
        JNC  DIST         ; mark >= 80
        CPI  60
        JNC  FIRST        ; 60 <= mark < 80
        CPI  45
        JNC  SECOND       ; 45 <= mark < 60
        CPI  32
        JNC  PASS         ; 32 <= mark < 45
        MVI  A,'F'        ; none of the above
        JMP  STORE
DIST:   MVI  A,'D'
        JMP  STORE
FIRST:  MVI  A,'1'
        JMP  STORE
SECOND: MVI  A,'2'
        JMP  STORE
PASS:   MVI  A,'P'
STORE:  STA  8060H
        HLT
