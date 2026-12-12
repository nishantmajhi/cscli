; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - square of a number by repeated addition
; n squared = n + n + ... + n (n times). Uses a 16-bit total so any 8-bit n works.
; Run: on an 8085 kit/simulator, n at 8050H, execute from 8000H; square at
;      8060H (low) and 8061H (high).
; Sample: 1EH (30) -> 0384H (900)

        ORG  8050H
        DB   1EH

        ORG  8000H
        LDA  8050H
        MOV  E,A
        MVI  D,00H        ; DE = n
        MOV  C,A          ; C = n, the number of additions
        LXI  H,0000H      ; HL = total
        ORA  A
        JZ   DONE         ; 0 squared = 0
LOOP:   DAD  D            ; total += n
        DCR  C
        JNZ  LOOP
DONE:   SHLD 8060H
        HLT
