; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - 1's and 2's complement
; 1's complement inverts every bit (CMA). 2's complement = 1's complement + 1;
; it is how the 8085 represents negative numbers. Also shows the 16-bit case.
; Run: on an 8085 kit/simulator, 8-bit number at 8050H, 16-bit number at
;      8051H-8052H; execute from 8000H; results at 8060H-8065H.
; Sample: 96H -> 1's=69H 2's=6AH;  1200H -> 1's=EDFFH 2's=EE00H

        ORG  8050H
        DB   96H          ; 8-bit number
        DW   1200H        ; 16-bit number (stored 00H, 12H)

        ORG  8000H
; ---- 8-bit ----
        LDA  8050H        ; A <- number
        CMA               ; A <- NOT A (1's complement)
        STA  8060H        ; store 1's complement
        INR  A            ; add 1 -> 2's complement
        STA  8061H        ; store 2's complement
; ---- 16-bit ----
        LHLD 8051H        ; HL <- 16-bit number
        MOV  A,L
        CMA
        MOV  L,A          ; complement the low byte
        MOV  A,H
        CMA
        MOV  H,A          ; complement the high byte
        SHLD 8062H        ; store 16-bit 1's complement (8062H-8063H)
        INX  H            ; +1 (INX carries into H automatically)
        SHLD 8064H        ; store 16-bit 2's complement (8064H-8065H)
        HLT
