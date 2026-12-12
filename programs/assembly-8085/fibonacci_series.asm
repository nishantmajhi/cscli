; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - Fibonacci series
; Generates the first N Fibonacci numbers (0, 1, 1, 2, 3, 5, ...) into memory.
; Each new term is the sum of the previous two, kept in registers B and C.
; Run: on an 8085 kit/simulator, N (2-14) at 8050H, execute from 8000H; the
;      series is stored from 8060H.
; Sample: N=0AH -> 00 01 01 02 03 05 08 0D 15 22

        ORG  8050H
        DB   0AH

        ORG  8000H
        LDA  8050H
        MOV  D,A          ; D = how many terms remain to be stored
        LXI  H,8060H      ; HL -> where the series goes
        MVI  B,00H        ; B = F(i)   = 0
        MVI  C,01H        ; C = F(i+1) = 1
LOOP:   MOV  M,B          ; store the current term
        INX  H
        MOV  A,B
        ADD  C            ; A = F(i) + F(i+1) = F(i+2)
        MOV  B,C          ; shift the window forward:  B <- F(i+1)
        MOV  C,A          ;                            C <- F(i+2)
        DCR  D
        JNZ  LOOP
        HLT
