; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - BCD up counter and down counter
; Counts 00 to 99 in decimal using DAA, then counts back 99 to 00, showing
; each value on an output port with a delay between counts.
; (DAA only works after addition, so counting down adds 99H, i.e. -1 in BCD.)
; Run: on an 8085 kit, execute from 8000H and watch the LEDs on OUTPT.

OUTPT   EQU  40H          ; 8255 port A (change for your kit)
CTRL    EQU  43H          ; 8255 control register

        ORG  8000H
        LXI  SP,80FFH
        MVI  A,80H        ; all 8255 ports as outputs
        OUT  CTRL
START:  XRA  A            ; A = 00 (BCD)
UP:     OUT  OUTPT        ; show the count
        CALL DELAY
        ADI  01H          ; binary +1 ...
        DAA               ; ... corrected to BCD (09 -> 0A -> 10)
        CPI  99H
        JNZ  UP           ; count up until 99
DOWN:   OUT  OUTPT
        CALL DELAY
        ADI  99H          ; adding 99 in BCD = subtracting 1 (ignore the carry)
        DAA
        CPI  00H
        JNZ  DOWN         ; count down until 00
        JMP  START        ; repeat forever

; DELAY: preserves A (the count) by saving it on the stack with PUSH PSW.
DELAY:  PUSH PSW          ; save A and flags
        PUSH D
        LXI  D,0FFFFH
DLOOP:  DCX  D
        MOV  A,D
        ORA  E
        JNZ  DLOOP
        POP  D
        POP  PSW          ; restore A and flags
        RET
