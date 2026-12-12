; Course: CSC487 Embedded Systems Programming
; Lab: GPIO programming (buzzer + switch + interrupt) - burglar alarm with siren
; A door switch on INT0 (P3.2) arms the alarm via an interrupt; the main loop
; then plays a two-tone siren (1 kHz / 2 kHz) on the buzzer and flashes an
; LED until the reset button on P3.3 is pressed.
; Assembler: sdas8051. Build: sdas8051 -los emb_buzzer_alarm.asm && sdld -i emb_buzzer_alarm.rel
; Hardware: door switch P3.2 -> GND, reset button P3.3 -> GND, passive buzzer
;           (transistor driver) on P1.2, LED on P1.0; 11.0592 MHz.

SPK     = P1.2
LED     = P1.0
RESET   = P3.3
ALARM   = 0x00                ; bit flag (RAM 20h.0): 1 = alarm active

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0003          ; INT0 vector
        ljmp  door_isr
        .org  0x0030
main:   mov   SP,#0x5F
        clr   ALARM
        clr   LED
        setb  RESET           ; input
        setb  IT0             ; INT0 on falling edge (door opened)
        setb  EX0
        setb  EA
idle:   jnb   ALARM,idle      ; wait for the interrupt to set the flag
siren:  cpl   LED             ; flash LED on each tone change
        mov   r3,#200         ; 200 half periods of 500 us = 100 ms at 1 kHz
low:    cpl   SPK
        mov   r7,#230         ; ~500 us (230 x 2 cycles x 1.085 us)
1$:     djnz  r7,1$
        djnz  r3,low
        mov   r3,#200         ; 200 half periods of 250 us = 50 ms at 2 kHz
high:   cpl   SPK
        mov   r7,#115         ; ~250 us
2$:     djnz  r7,2$
        djnz  r3,high
        jb    RESET,siren     ; keep sounding until RESET is pressed
        clr   ALARM           ; silence
        clr   SPK
        clr   LED
        sjmp  idle

door_isr:
        setb  ALARM           ; just set the flag; keep ISRs short
        reti
