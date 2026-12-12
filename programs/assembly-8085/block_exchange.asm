; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - exchange two blocks of memory
; Swaps N bytes of block 1 with N bytes of block 2 using B as temporary storage.
; Run: on an 8085 kit/simulator, N at 8050H, block 1 from 8051H, block 2 from
;      8061H; execute from 8000H; then examine both blocks.
; Sample: block1 = 01 02 03 04, block2 = A1 A2 A3 A4 -> swapped

        ORG  8050H
        DB   04H
        DB   01H, 02H, 03H, 04H        ; block 1
        ORG  8061H
        DB   0A1H, 0A2H, 0A3H, 0A4H    ; block 2

        ORG  8000H
        LDA  8050H
        MOV  C,A          ; C <- N
        LXI  H,8051H      ; HL -> block 1
        LXI  D,8061H      ; DE -> block 2
LOOP:   LDAX D            ; A <- byte of block 2
        MOV  B,M          ; B <- byte of block 1
        MOV  M,A          ; block 1 gets block 2's byte
        MOV  A,B
        STAX D            ; block 2 gets block 1's byte
        INX  H
        INX  D
        DCR  C
        JNZ  LOOP
        HLT
