; Course: CSC335 Microprocessor Based Design
; Unit 4: Timer programming - Timer 1, mode 2 (8-bit auto-reload)
; In mode 2 TH1 holds the reload value; on each overflow hardware copies TH1
; into TL1, so no reloading in software. TH1 = -184 gives 184 x 1.085 us
; = 200 us half period -> 2.5 kHz square wave on P1.5.
; Assembler: sdas8051. Build: sdas8051 -los timer1_mode2_square_wave.asm && sdld -i timer1_mode2_square_wave.rel
; Hardware: 11.0592 MHz crystal; buzzer or oscilloscope on P1.5.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   TMOD,#0x20      ; Timer 1: mode 2 (upper nibble = Timer 1)
        mov   TH1,#-184       ; reload value (256 - 184 = 48h)
        mov   TL1,#-184       ; first count starts from the same value
        setb  TR1             ; start; the timer now runs continuously
again:  jnb   TF1,.           ; wait for overflow
        clr   TF1             ; clear the flag (TL1 already reloaded)
        cpl   P1.5            ; toggle the pin every 200 us
        sjmp  again
