; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - subroutines, nested CALL and RET
; Main program calls SUMSQ, which itself calls SQUARE (a nested call).
; CALL pushes the return address; RET pops it. Registers that a subroutine
; uses are saved with PUSH and restored with POP so the caller is not disturbed.
; Run: on an 8085 kit/simulator, X at 8050H and Y at 8051H (each <= 0FH),
;      execute from 8000H; X*X + Y*Y is stored at 8060H.
; Sample: X=03H, Y=04H -> 19H (25)

        ORG  8050H
        DB   03H, 04H

        ORG  8000H
        LXI  SP,80FFH     ; always set up the stack before the first CALL
        LDA  8050H
        MOV  B,A          ; B = X (parameter 1)
        LDA  8051H
        MOV  C,A          ; C = Y (parameter 2)
        CALL SUMSQ        ; result returned in A
        STA  8060H
        HLT

; SUMSQ: A <- B*B + C*C. Preserves B, C, D, E.
SUMSQ:  PUSH D            ; save DE, which we use as scratch
        MOV  A,B
        CALL SQUARE       ; nested call: A <- B*B
        MOV  D,A          ; D = X*X
        MOV  A,C
        CALL SQUARE       ; A <- C*C
        ADD  D            ; A = X*X + Y*Y
        POP  D            ; restore DE
        RET               ; back to the main program

; SQUARE: A <- A*A by repeated addition (A <= 0FH). Preserves B, C, E.
SQUARE: PUSH B
        MOV  B,A          ; B = n (the number to add)
        MOV  C,A          ; C = n (counter)
        XRA  A            ; A = 0
        ORA  C
        JZ   SQEND        ; 0 squared = 0 (A already 0)
        XRA  A
SQLP:   ADD  B
        DCR  C
        JNZ  SQLP
SQEND:  POP  B
        RET
