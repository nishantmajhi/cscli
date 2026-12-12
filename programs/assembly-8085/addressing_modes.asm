; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - Addressing modes
; One example of each 8085 addressing mode: immediate, register, direct,
; register indirect (via HL and via BC/DE) and implied (implicit).
; Run: key in from 8000H on an 8085 trainer kit or simulator, store a byte at
;      8050H, execute from 8000H, and examine 8060H-8063H.
; Sample: [8050H]=0AH -> [8060H]=0AH [8061H]=0FH [8062H]=19H [8063H]=E6H

        ORG  8050H
        DB   0AH          ; input byte used by the direct-mode example

        ORG  8000H
; 1. Immediate addressing: the operand is part of the instruction itself.
        MVI  B,05H        ; B <- 05H (the data 05H follows the opcode)
; 2. Direct addressing: the instruction holds the 16-bit memory address.
        LDA  8050H        ; A <- [8050H]
        STA  8060H        ; [8060H] <- A   (copy of the input)
; 3. Register addressing: operands are CPU registers.
        ADD  B            ; A <- A + B  (0AH + 05H = 0FH)
; 4. Register indirect addressing: HL holds the address of the operand.
        LXI  H,8061H      ; HL points to 8061H
        MOV  M,A          ; [HL] <- A, so [8061H] = 0FH ("M" means memory at HL)
        INX  H            ; HL = 8062H
        ADI  0AH          ; immediate again: A = 0FH + 0AH = 19H
        MOV  M,A          ; [8062H] = 19H
;    Register indirect with BC or DE uses LDAX / STAX.
        LXI  D,8063H      ; DE points to 8063H
; 5. Implied (implicit) addressing: the operand is understood (always A).
        CMA               ; A <- NOT A = E6H (no operand written; A is implied)
        STAX D            ; [DE] <- A, so [8063H] = E6H
        HLT               ; end of program
