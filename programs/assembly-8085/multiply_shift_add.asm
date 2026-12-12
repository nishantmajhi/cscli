; Course: CSC167 Microprocessor
; Unit 4 / Lab 3: Multiplication by the shift-and-add method
; Like long multiplication in binary: for each of the 8 multiplier bits,
; shift the partial product left and add the multiplicand when the bit is 1.
; Only 8 loop passes are needed, however large the multiplier is.
; Run: on an 8085 kit/simulator, multiplicand at 8050H, multiplier at 8051H,
;      execute from 8000H; 16-bit product at 8052H (low), 8053H (high).
; Sample: 0C8H x 64H (200 x 100) = 4E20H -> [8052H]=20H [8053H]=4EH

        ORG  8050H
        DB   0C8H, 64H    ; multiplicand = 200, multiplier = 100

        ORG  8000H
        LDA  8050H
        MOV  E,A
        MVI  D,00H        ; DE = multiplicand (16 bits)
        LDA  8051H        ; A = multiplier, examined from its MSB
        LXI  H,0000H      ; HL = partial product
        MVI  B,08H        ; 8 bits to process
NEXT:   DAD  H            ; HL <- HL + HL, i.e. shift the product left by 1
        RAL               ; rotate A left through carry: CY <- MSB of multiplier
        JNC  NOADD        ; bit was 0 -> nothing to add
        DAD  D            ; bit was 1 -> add the multiplicand
NOADD:  DCR  B            ; one bit done
        JNZ  NEXT         ; loop for all 8 bits
        SHLD 8052H        ; store the 16-bit product
        HLT
