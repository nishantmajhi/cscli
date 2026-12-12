; Course: CSC167 Microprocessor
; Unit 6: Input/Output Interfaces - programming the 8255A PPI in mode 0
; Control word 90H = 1 001 0 0 0 0: I/O mode, port A input, port B output,
; port C output, all in mode 0 (simple I/O). Switches on port A are copied
; to LEDs on port B, and port C bit 0 is toggled using the BSR mode.
; Run: on an 8085 kit with an 8255 (addresses vary by kit - edit the EQUs),
;      execute from 8000H, flip the switches on port A and watch port B.

PORTA   EQU  40H          ; 8255 port A (input: switches)
PORTB   EQU  41H          ; 8255 port B (output: LEDs)
PORTC   EQU  42H          ; 8255 port C
CTRL    EQU  43H          ; 8255 control register

        ORG  8000H
        MVI  A,90H        ; control word: PA = input, PB/PC = output, mode 0
        OUT  CTRL
LOOP:   IN   PORTA        ; read the switch settings
        OUT  PORTB        ; show them on the LEDs
        CMA               ; inverted copy ...
        OUT  PORTC        ; ... on port C
        MVI  A,01H        ; BSR word 0 xxx 000 1: set PC0 (D7 = 0 selects BSR)
        OUT  CTRL
        MVI  A,00H        ; BSR word 0 xxx 000 0: reset PC0
        OUT  CTRL         ; (gives a pulse on PC0 every pass of the loop)
        JMP  LOOP
