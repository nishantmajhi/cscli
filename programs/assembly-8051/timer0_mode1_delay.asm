; Course: CSC335 Microprocessor Based Design
; Unit 4: Timer programming - Timer 0, mode 1 (16-bit) delay, polling TF0
; Timer clock = 11.0592 MHz / 12 = 921.6 kHz (1.085 us per count).
; 50 ms = 46083 counts -> load 65536 - 46083 = 19453 = 4BFDh into TH0:TL0.
; 10 overflows = 500 ms: P1.0 gives a 1 Hz square wave (LED blinks).
; Assembler: sdas8051. Build: sdas8051 -los timer0_mode1_delay.asm && sdld -i timer0_mode1_delay.rel
; Hardware: 11.0592 MHz crystal, LED or oscilloscope on P1.0.

COUNT   = 65536-46083         ; reload value for 50 ms

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   TMOD,#0x01      ; Timer 0: GATE=0, C/T=0 (timer), M1M0=01 (16-bit)
loop:   cpl   P1.0            ; toggle the output
        mov   r7,#10          ; 10 x 50 ms = 500 ms
        acall delay50
        sjmp  loop

; delay50: R7 x 50 ms using Timer 0
delay50:
        mov   TH0,#>COUNT     ; high byte of 4BFDh
        mov   TL0,#<COUNT     ; low byte
        setb  TR0             ; start Timer 0
        jnb   TF0,.           ; wait until it overflows (FFFFh -> 0000h)
        clr   TR0             ; stop the timer
        clr   TF0             ; clear the overflow flag (software must do it)
        djnz  r7,delay50
        ret
