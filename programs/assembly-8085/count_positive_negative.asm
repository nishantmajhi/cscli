; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - counting positive, negative and zero
; In signed (2's complement) bytes, bit 7 is the sign. ORA A sets the S and Z
; flags from A without changing it, so JM (jump if minus) and JZ can test it.
; Run: on an 8085 kit/simulator, N at 8050H, data from 8051H; execute from
;      8000H; positive count at 8060H, negative at 8061H, zero at 8062H.
; Sample: 12 F0 00 7F 80 05 FF -> positive=3, negative=3, zero=1

        ORG  8050H
        DB   07H
        DB   12H, 0F0H, 00H, 7FH, 80H, 05H, 0FFH

        ORG  8000H
        LXI  H,8050H
        MOV  C,M          ; C <- N
        MVI  B,00H        ; B = positive count
        MVI  D,00H        ; D = negative count
        MVI  E,00H        ; E = zero count
LOOP:   INX  H
        MOV  A,M          ; A <- element
        ORA  A            ; update S and Z flags from A
        JZ   ZERO         ; multiple if-then: zero?
        JM   NEG          ; negative (S = 1, bit 7 set)?
        INR  B            ; otherwise positive
        JMP  NEXT
NEG:    INR  D
        JMP  NEXT
ZERO:   INR  E
NEXT:   DCR  C
        JNZ  LOOP
        MOV  A,B
        STA  8060H
        MOV  A,D
        STA  8061H
        MOV  A,E
        STA  8062H
        HLT
