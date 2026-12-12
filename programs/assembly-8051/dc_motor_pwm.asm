; Course: CSC335 Microprocessor Based Design
; Unit 2: Actuators / control - DC motor speed (PWM) and direction (L293D)
; Timer 0 (mode 2) interrupts every 100 us. A software counter runs 0..255;
; the enable pin is high while counter < duty, giving a PWM period of
; 25.6 ms with duty = P1 switch value / 256. P3.3 selects direction.
; The ISR uses register bank 1 so it does not disturb the main program.
; Assembler: sdas8051. Build: sdas8051 -los dc_motor_pwm.asm && sdld -i dc_motor_pwm.rel
; Hardware: L293D IN1 = P2.0, IN2 = P2.1, EN1 = P2.2; 8 speed switches on P1;
;           direction switch on P3.3; 11.0592 MHz.

IN1     = P2.0
IN2     = P2.1
ENA     = P2.2
DIRSW   = P3.3
DUTY    = 0x30                ; RAM: current duty cycle (0-255)

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x000B          ; Timer 0 vector
        ljmp  pwm_isr
        .org  0x0030
main:   mov   SP,#0x5F
        mov   P1,#0xFF        ; speed switches as input
        setb  DIRSW
        clr   ENA
        mov   DUTY,#0
        mov   TMOD,#0x02      ; Timer 0, mode 2 (auto-reload)
        mov   TH0,#-92        ; 92 x 1.085 us = 100 us
        mov   TL0,#-92
        mov   0x08,#0         ; R0 of bank 1 (address 08h) = PWM counter
        setb  ET0
        setb  EA
        setb  TR0
loop:   mov   DUTY,P1         ; read the requested speed
        jb    DIRSW,fwd
        clr   IN1             ; reverse: IN1 = 0, IN2 = 1
        setb  IN2
        sjmp  loop
fwd:    setb  IN1             ; forward: IN1 = 1, IN2 = 0
        clr   IN2
        sjmp  loop

; pwm_isr: called every 100 us
pwm_isr:
        push  PSW
        push  ACC
        setb  RS0             ; select register bank 1 (RS1:RS0 = 01)
        inc   r0              ; bank-1 R0 = PWM phase counter 0..255
        mov   a,r0
        clr   c
        subb  a,DUTY          ; CY = 1 while counter < duty
        mov   ENA,c           ; motor enabled for the first DUTY counts
        pop   ACC
        pop   PSW             ; restores the old register bank too
        reti
