; Course: CSC335 Microprocessor Based Design
; Unit 4: Interrupt programming - serial port interrupt (vector 0023h)
; Reception is handled in the ISR (RI), so the main loop keeps doing its own
; job: copying switches P2 to LEDs P0. Received bytes appear on P1.
; One vector serves both RI and TI, so the ISR checks which flag is set.
; Assembler: sdas8051. Build: sdas8051 -los serial_interrupt.asm && sdld -i serial_interrupt.rel
; Hardware: 11.0592 MHz; serial at 9600 8N1; LEDs on P0 and P1; switches on P2.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0023          ; serial interrupt vector
        ljmp  ser_isr
        .org  0x0030
main:   mov   SP,#0x5F
        mov   TMOD,#0x20
        mov   TH1,#0xFD       ; 9600 baud
        mov   SCON,#0x50
        setb  TR1
        setb  ES              ; enable the serial interrupt
        setb  EA
        mov   P2,#0xFF        ; P2 as input
loop:   mov   P0,P2           ; foreground task
        sjmp  loop

ser_isr:
        jnb   RI,tx           ; not a receive interrupt -> must be TI
        push  ACC             ; the ISR uses A: save it for the main program
        mov   a,SBUF          ; read the received byte
        clr   RI
        mov   P1,a            ; show it
        mov   SBUF,a          ; echo it back (TI will interrupt when done)
        pop   ACC             ; restore A
        reti
tx:     clr   TI              ; transmission finished; just clear the flag
        reti
