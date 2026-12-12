; Course: CSC167 Microprocessor
; Unit 4 / Lab 3: Multiplication by repeated addition
; The 8085 has no multiply instruction, so A x B is computed by adding the
; multiplicand to a 16-bit total B times. The product can be up to 16 bits.
; Run: on an 8085 kit/simulator, multiplicand at 8050H, multiplier at 8051H,
;      execute from 8000H; product at 8052H (low) and 8053H (high).
; Sample: 0FFH x 0AH = 09F6H -> [8052H]=F6H [8053H]=09H

        ORG  8050H
        DB   0FFH, 0AH    ; multiplicand = 255, multiplier = 10

        ORG  8000H
        LDA  8050H
        MOV  E,A          ; E <- multiplicand
        MVI  D,00H        ; DE = 16-bit multiplicand (00:E)
        LDA  8051H
        MOV  C,A          ; C <- multiplier, used as the loop counter
        LXI  H,0000H      ; HL = running product, start at 0
        MOV  A,C
        ORA  A            ; set flags from A: is the multiplier zero?
        JZ   DONE         ; anything x 0 = 0, skip the loop
LOOP:   DAD  D            ; HL <- HL + DE (add the multiplicand once)
        DCR  C            ; one addition done
        JNZ  LOOP         ; repeat until C becomes 0
DONE:   SHLD 8052H        ; store product: L at 8052H, H at 8053H
        HLT
