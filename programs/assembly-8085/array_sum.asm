; Course: CSC167 Microprocessor
; Unit 4 / Lab 3: Arrays - sum of N numbers with carry
; Adds N 8-bit numbers; carries are accumulated in B so the 16-bit sum is
; B (high) : A (low).
; Run: on an 8085 kit/simulator, N at 8050H, data from 8051H; execute from
;      8000H; sum at 8060H (low) and 8061H (high).
; Sample: FF 80 40 20 C0 -> 29FH -> [8060H]=9FH [8061H]=02H

        ORG  8050H
        DB   05H
        DB   0FFH, 80H, 40H, 20H, 0C0H

        ORG  8000H
        LXI  H,8050H
        MOV  C,M          ; C <- N
        XRA  A            ; A = 0 (and CY = 0): running low byte
        MOV  B,A          ; B = 0: running high byte (carries)
LOOP:   INX  H
        ADD  M            ; A <- A + element
        JNC  NOCARRY
        INR  B            ; carry out of 8 bits -> add 1 to the high byte
NOCARRY:DCR  C
        JNZ  LOOP
        STA  8060H        ; low byte of the sum
        MOV  A,B
        STA  8061H        ; high byte of the sum
        HLT
