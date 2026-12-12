; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - stack operations
; The stack grows downward. PUSH stores a register pair (high byte at SP-1,
; low byte at SP-2); POP reads it back in reverse (LIFO). Also shows PUSH PSW,
; XTHL and SPHL, and how swapping pairs through the stack works.
; Run: on an 8085 kit/simulator, execute from 8000H; examine 8060H-8065H and
;      the stack area 80FAH-80FFH.
; Result: [8060H]=22 11 [8062H]=44 33 [8064H]=AA (A restored)

        ORG  8000H
        LXI  SP,8100H     ; stack top: first PUSH writes 80FFH and 80FEH
        LXI  B,1122H      ; BC = 1122H
        LXI  D,3344H      ; DE = 3344H
        PUSH B            ; [80FFH]=11 [80FEH]=22, SP = 80FEH
        PUSH D            ; [80FDH]=33 [80FCH]=44, SP = 80FCH
        POP  B            ; LIFO: BC <- 3344H (last pushed comes out first)
        POP  D            ; DE <- 1122H  -> BC and DE have been swapped
        XCHG              ; HL <- 1122H
        SHLD 8060H        ; store 22 11
        MOV  H,B
        MOV  L,C          ; HL <- 3344H
        SHLD 8062H        ; store 44 33

        MVI  A,0AAH
        PUSH PSW          ; save A and the flag register together
        XRA  A            ; destroy A (A = 0, flags change)
        POP  PSW          ; A = AAH again, flags restored
        STA  8064H

        LXI  H,5566H
        PUSH H            ; top of stack = 5566H
        LXI  H,7788H
        XTHL              ; exchange HL with the top of stack: HL=5566H, TOS=7788H
        POP  D            ; DE <- 7788H
        LXI  H,8100H
        SPHL              ; SP <- HL (reset the stack pointer)
        HLT
