; Course: CSC167 Microprocessor
; Unit 6: Programmable Interrupt Controller 8259A - initialisation for 8085
; Single 8259A, edge triggered, call-address interval 4, vector table at
; 8100H. ICW1/ICW2 select the vector address; OCW1 masks IR lines; the ISR
; ends with a non-specific EOI (OCW2 = 20H). The 8259 drives the 8085 INTR pin.
; Run: on an 8085 kit with an 8259A at ports 20H/21H (edit the EQUs),
;      execute from 8000H; a pulse on IR0 increments the byte at 8060H.

PIC0    EQU  20H          ; 8259 port with A0 = 0 (ICW1, OCW2, OCW3)
PIC1    EQU  21H          ; 8259 port with A0 = 1 (ICW2, OCW1)

        ORG  8100H        ; vector table: IR0 at 8100H, IR1 at 8104H, ...
        JMP  IR0ISR       ; IR0 entry (interval of 4 bytes per entry)

        ORG  8000H
        LXI  SP,80FFH
        XRA  A
        STA  8060H        ; IR0 counter
        MVI  A,16H        ; ICW1: A7-A5=000 (vector bits), 1, LTIM=0 (edge),
        OUT  PIC0         ;       ADI=1 (interval 4), SNGL=1, IC4=0
        MVI  A,81H        ; ICW2: A15-A8 of the vector table = 81H
        OUT  PIC1
        MVI  A,0FEH       ; OCW1: mask all IR lines except IR0
        OUT  PIC1
        EI                ; let INTR through to the 8085
WAIT:   JMP  WAIT         ; main program: wait for interrupts

IR0ISR: PUSH PSW
        LDA  8060H
        INR  A            ; count the IR0 interrupt
        STA  8060H
        MVI  A,20H        ; OCW2: non-specific end of interrupt
        OUT  PIC0
        POP  PSW
        EI
        RET
