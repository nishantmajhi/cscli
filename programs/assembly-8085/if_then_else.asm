; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - If-Then-Else structure
;   IF (X >= Y) THEN  result = X - Y  ELSE  result = Y - X
; i.e. the absolute difference |X - Y|. CMP sets CY when X < Y.
; Run: on an 8085 kit/simulator, X at 8050H, Y at 8051H, execute from 8000H;
;      |X - Y| at 8060H and 01H at 8061H if X >= Y (else 00H).
; Sample: X=25H, Y=60H -> [8060H]=3BH [8061H]=00H

        ORG  8050H
        DB   25H, 60H     ; X, Y

        ORG  8000H
        LDA  8051H
        MOV  B,A          ; B = Y
        LDA  8050H        ; A = X
        CMP  B            ; condition: X - Y (flags only)
        JC   ELSE         ; X < Y -> go to the ELSE part
THEN:   SUB  B            ; THEN part: A = X - Y
        MVI  C,01H        ; flag: X >= Y
        JMP  ENDIF        ; skip over the ELSE part
ELSE:   MOV  C,A          ; ELSE part: compute Y - X
        MOV  A,B
        SUB  C            ; A = Y - X
        MVI  C,00H        ; flag: X < Y
ENDIF:  STA  8060H
        MOV  A,C
        STA  8061H
        HLT
