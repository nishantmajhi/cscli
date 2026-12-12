; Course: CSC167 Microprocessor
; Unit 3/4: T-states and timing - software delay loops
; Calculates delays from instruction T-states (3.072 MHz clock, T = 0.3255 us).
;   8-bit loop : MVI C,n (7T) + n x (DCR 4T + JNZ 10T) - 3T  = 7 + 14n - 3 T
;   16-bit loop: LXI D,n (10T) + n x (DCX 6 + MOV 4 + ORA 4 + JNZ 10) - 3T
;              = 10 + 24n - 3 T;  n = 64000 (FA00H) -> 1536007 T = 0.5 s
; Run: on an 8085 kit, execute from 8000H; the output port (OUTPT, see the kit
;      manual; 8255 port A is assumed here) shows a binary count every 0.5 s.

OUTPT   EQU  40H          ; output port address - change to suit your kit
CTRL    EQU  43H          ; 8255 control register address

        ORG  8000H
        LXI  SP,80FFH     ; stack for the delay subroutine
        MVI  A,80H        ; 8255 control word: all ports output, mode 0
        OUT  CTRL
        MVI  B,00H        ; B = count shown on the LEDs
SHOW:   MOV  A,B
        OUT  OUTPT        ; display the count
        CALL DELAY        ; wait about 0.5 s
        INR  B            ; next value (wraps FFH -> 00H)
        JMP  SHOW         ; forever

; DELAY: about 0.5 s using a 16-bit counter in DE (A and flags are destroyed).
DELAY:  LXI  D,0FA00H     ; 10T  n = 64000
DLOOP:  DCX  D            ;  6T  DCX does NOT set flags, so ...
        MOV  A,D          ;  4T  ... test DE = 0 by ORing its two halves
        ORA  E            ;  4T  Z = 1 only when D = E = 0
        JNZ  DLOOP        ; 10T (7T on the last pass)
        RET               ; 10T

; DELAY8: short delay with an 8-bit counter: 7 + 14 x 255 - 3 = 3574 T = 1.16 ms
DELAY8: MVI  C,0FFH       ;  7T
D8LOOP: DCR  C            ;  4T  DCR does set the Z flag
        JNZ  D8LOOP       ; 10T / 7T
        RET
