; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - 16-bit addition with carry
; Adds two 16-bit numbers in two ways: byte-wise with ADD/ADC, and with the
; single 16-bit instruction DAD. Numbers are stored low byte first.
; Run: on an 8085 kit/simulator, number 1 at 8050H-8051H, number 2 at
;      8052H-8053H; execute from 8000H; result at 8054H-8056H (low, high, carry).
; Sample: 9A78H + B6F5H = 1516DH -> [8054H]=6DH [8055H]=51H [8056H]=01H

        ORG  8050H
        DB   78H, 9AH     ; number 1 = 9A78H (low byte first)
        DB   0F5H, 0B6H   ; number 2 = B6F5H (a leading 0 marks F5 as a number)

        ORG  8000H
; Method 1: add the low bytes with ADD, then the high bytes with ADC.
        LXI  H,8050H      ; HL points to number 1
        MOV  A,M          ; A <- low byte of number 1
        INX  H
        INX  H            ; HL -> low byte of number 2 (8052H)
        ADD  M            ; A <- low1 + low2, CY = carry out of the low byte
        STA  8054H        ; store low byte of the result
        LDA  8051H        ; A <- high byte of number 1 (LDA does not change CY)
        INX  H            ; HL -> high byte of number 2
        ADC  M            ; A <- high1 + high2 + CY (carry from the low byte)
        STA  8055H        ; store high byte of the result
        MVI  A,00H        ; MVI does not change flags either
        ACI  00H          ; A <- 0 + 0 + CY, the final carry
        STA  8056H        ; store carry

; Method 2: DAD adds a register pair to HL in one instruction (only CY is set).
        LHLD 8050H        ; HL <- number 1
        XCHG              ; DE <- number 1
        LHLD 8052H        ; HL <- number 2
        DAD  D            ; HL <- HL + DE, CY = carry out of bit 15
        SHLD 8057H        ; store the same sum at 8057H-8058H for comparison
        HLT
