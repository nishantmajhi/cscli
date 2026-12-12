; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - logical and rotate instructions
; AND (mask bits off), OR (set bits), XOR (toggle bits), CMA (invert) and
; the four rotates RLC, RRC, RAL, RAR. Each result is stored for inspection.
; Run: on an 8085 kit/simulator, execute from 8000H and examine 8060H-8067H.
; Result with 0A6H: AND=06 OR=AF XOR=59 CMA=59 RLC=4D RRC=53 RAL=4C RAR=53

        ORG  8000H
        MVI  B,0A6H       ; test pattern 1010 0110
        MOV  A,B
        ANI  0FH          ; AND: keep the low nibble only -> 06H
        STA  8060H
        MOV  A,B
        ORI  0FH          ; OR: force the low nibble to 1s -> AFH
        STA  8061H
        MOV  A,B
        XRI  0FFH         ; XOR with FFH toggles every bit -> 59H
        STA  8062H
        MOV  A,B
        CMA               ; complement gives the same as XOR FFH -> 59H
        STA  8063H
        MOV  A,B
        RLC               ; rotate left: bit 7 -> bit 0 and CY -> 4DH, CY=1
        STA  8064H
        MOV  A,B
        RRC               ; rotate right: bit 0 -> bit 7 and CY -> 53H, CY=0
        STA  8065H
        STC
        CMC               ; CY = 0 before the through-carry rotates
        MOV  A,B
        RAL               ; left through carry: CY(0) -> bit 0 -> 4CH, CY=1
        STA  8066H
        STC
        CMC               ; CY = 0 again
        MOV  A,B
        RAR               ; right through carry: CY(0) -> bit 7 -> 53H, CY=0
        STA  8067H
        HLT
