; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - While-Do and Repeat-Until loops
; WHILE-DO tests the condition first (body may run 0 times).
; REPEAT-UNTIL runs the body first and tests at the end (at least once).
; Both compute the sum 1 + 2 + ... + N here.
; Run: on an 8085 kit/simulator, N at 8050H, execute from 8000H; while-do sum
;      at 8060H, repeat-until sum at 8061H.
; Sample: N=0AH -> both 37H (55);  N=00H -> while-do gives 00H

        ORG  8050H
        DB   0AH

        ORG  8000H
; ---- WHILE (C != 0) DO { sum += C; C-- } ----
        LDA  8050H
        MOV  C,A          ; C = N
        MVI  B,00H        ; B = sum
WHILE:  MOV  A,C
        ORA  A            ; test the condition C != 0 at the TOP
        JZ   ENDWH        ; false -> leave the loop
        MOV  A,B
        ADD  C            ; body: sum += C
        MOV  B,A
        DCR  C
        JMP  WHILE        ; go back and test again
ENDWH:  MOV  A,B
        STA  8060H

; ---- REPEAT { sum += C; C-- } UNTIL (C == 0) ----
        LDA  8050H
        MOV  C,A
        MVI  B,00H
REPEAT: MOV  A,B          ; body executes first
        ADD  C
        MOV  B,A
        DCR  C            ; DCR sets Z when C reaches 0
        JNZ  REPEAT       ; condition tested at the BOTTOM
        MOV  A,B          ; (with N = 0 this would run 256 times: the classic
        STA  8061H        ;  pitfall of repeat-until)
        HLT
