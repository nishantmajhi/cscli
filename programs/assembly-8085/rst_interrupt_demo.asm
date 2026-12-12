; Course: CSC167 Microprocessor
; Unit 5/6: Interrupts in 8085 - RST 7.5 with SIM/RIM and a software RST
; Main program counts on an output port. Each pulse on the RST 7.5 pin (a
; key on most kits) jumps to vector 003CH, whose ISR increments a counter at
; 8060H. SIM sets the interrupt masks; RIM reads pending/mask status.
; Run: on an 8085 kit, execute from 8000H. Kits keep the vectors in ROM and
;      redirect them to RAM (see the kit manual); put "JMP ISR75" there.
;      In a simulator, the ORG 003CH block below provides the vector.
; SIM byte: SDO SDE X R7.5 MSE M7.5 M6.5 M5.5 ; RIM byte: SID I7.5 I6.5 I5.5 IE M7.5 M6.5 M5.5

OUTPT   EQU  40H          ; 8255 port A (kit specific)
CTRL    EQU  43H          ; 8255 control register

        ORG  003CH        ; hardware vector of RST 7.5 (= 7.5 x 8)
        JMP  ISR75

        ORG  0028H        ; vector of the software interrupt RST 5 (5 x 8)
        JMP  SOFT5        ; (on a kit RST 5 may belong to the monitor)

        ORG  8000H
        LXI  SP,80FFH     ; the ISR's return address is pushed on the stack
        MVI  A,80H
        OUT  CTRL         ; 8255: all ports output
        XRA  A
        STA  8060H        ; interrupt counter = 0
        MVI  A,1BH        ; 0001 1011: R7.5=1 (clear pending 7.5), MSE=1,
        SIM               ;   M7.5=0 (enable), M6.5=1, M5.5=1 (masked)
        EI                ; enable interrupts globally (INTE flip-flop = 1)
        RST  5            ; software interrupt: behaves like CALL 0028H
        MVI  B,00H
MAIN:   MOV  A,B
        OUT  OUTPT        ; the main job: keep showing a running count
        INR  B
        RIM               ; A <- interrupt status (bit 6 = RST 7.5 pending)
        STA  8062H        ; save it so it can be examined
        JMP  MAIN

; ISR for RST 7.5. The 8085 disables interrupts on entry, so EI before RET.
ISR75:  PUSH PSW          ; save everything the ISR changes
        LDA  8060H
        INR  A            ; count this interrupt
        STA  8060H
        POP  PSW
        EI                ; re-enable interrupts
        RET               ; return to the interrupted instruction

; Handler for the software interrupt RST 5: marks 8061H with 55H.
SOFT5:  PUSH PSW
        MVI  A,55H
        STA  8061H
        POP  PSW
        RET
