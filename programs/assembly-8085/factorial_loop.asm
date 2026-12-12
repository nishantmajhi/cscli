; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - factorial using nested loops
; n! = n x (n-1) x ... x 1. Each multiplication is done by repeated 16-bit
; addition inside a subroutine. 8! = 40320 = 9D80H is the largest that fits.
; Run: on an 8085 kit/simulator, n (0-8) at 8050H, execute from 8000H;
;      n! stored at 8060H (low) and 8061H (high).
; Sample: 07H -> 13B0H (5040)

        ORG  8050H
        DB   07H

        ORG  8000H
        LXI  SP,80FFH     ; stack for CALL/RET
        LXI  H,0001H      ; HL = result, 0! = 1! = 1
        LDA  8050H
        MOV  B,A          ; B = current multiplier, counts down from n
        CPI  02H
        JC   STORE        ; n < 2 -> answer is 1
LOOP:   CALL MULHLB       ; HL <- HL x B
        DCR  B
        MOV  A,B
        CPI  01H
        JNZ  LOOP         ; continue down to x 2
STORE:  SHLD 8060H
        HLT

; MULHLB: HL <- HL x B by repeated addition (B >= 1). Uses DE and C.
MULHLB: PUSH B            ; keep the caller's B (the loop counter)
        XCHG              ; DE <- old HL (the value to add)
        LXI  H,0000H      ; HL <- 0
        MOV  C,B          ; C = number of additions
ADDLP:  DAD  D            ; HL += DE
        DCR  C
        JNZ  ADDLP
        POP  B            ; restore B
        RET
