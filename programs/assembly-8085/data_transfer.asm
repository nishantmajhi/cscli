; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - Data transfer (copy) instructions
; Shows MVI, MOV, LXI, LDA, STA, LHLD, SHLD, LDAX, STAX and XCHG. None of them
; change the flags: data transfer only copies, it never computes.
; Run: key in from 8000H on an 8085 trainer kit (or GNUSim8085 / any 8085
;      simulator), execute from 8000H, then examine memory 8060H-8065H.
; Result: [8060H]=25H [8061H]=25H [8062H]=34H [8063H]=12H [8064H]=34H [8065H]=12H

        ORG  8000H
        MVI  A,25H        ; immediate: load the constant 25H into A
        MOV  B,A          ; register: copy A into B (A is unchanged)
        MOV  C,B          ; copy B into C, so now A = B = C = 25H
        STA  8060H        ; direct: store A into memory location 8060H
        MOV  A,C          ; bring the copy in C back to A
        STA  8061H        ; second copy at 8061H

        LXI  H,1234H      ; load the 16-bit constant 1234H into pair HL (H=12H, L=34H)
        SHLD 8062H        ; store L at 8062H and H at 8063H (low byte first)
        LHLD 8062H        ; read the two bytes back into L and H again
        XCHG              ; swap HL with DE: now DE = 1234H, HL = old DE

        LXI  B,8064H      ; BC will be used as a memory pointer
        MOV  A,E          ; A = 34H (low byte of DE)
        STAX B            ; indirect store: memory[BC] <- A, i.e. [8064H] = 34H
        INX  B            ; point to the next byte, 8065H
        MOV  A,D          ; A = 12H (high byte)
        STAX B            ; [8065H] = 12H
        LDAX B            ; indirect load: A <- memory[BC] (reads 12H back)
        HLT               ; stop the processor (use RST 1 on kits with a monitor)
