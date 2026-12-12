; Course: CSC167 Microprocessor
; Unit 4 / Lab 3: Arrays - smallest number in an array
; Same scan as the largest-number program, but keeps the minimum: replace A
; whenever the element is smaller (CMP sets CY = 0 when A >= element).
; Run: on an 8085 kit/simulator, N at 8050H, the numbers from 8051H; execute
;      from 8000H; the smallest number is stored at 8060H.
; Sample: N=6, 23 7F 05 C4 91 3A -> [8060H]=05H

        ORG  8050H
        DB   06H
        DB   23H, 7FH, 05H, 0C4H, 91H, 3AH

        ORG  8000H
        LXI  H,8050H      ; HL -> count
        MOV  C,M          ; C <- N
        INX  H            ; HL -> first element
        MOV  A,M          ; first element is the smallest so far
        DCR  C
        JZ   STORE
NEXT:   INX  H            ; next element
        CMP  M            ; A - [HL]: CY = 1 if A < [HL]
        JC   SKIP         ; A already smaller -> keep it
        MOV  A,M          ; [HL] <= A: new smallest
SKIP:   DCR  C
        JNZ  NEXT
STORE:  STA  8060H        ; store the smallest
        HLT
