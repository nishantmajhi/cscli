; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Programming - I/O ports and software delay (blink LEDs)
; Toggles all eight LEDs on port 1 every 500 ms using a nested DJNZ delay.
; Assembler: sdas8051 (SDCC asxxxx syntax). Build: sdas8051 -los led_blink.asm
;            then sdld -i led_blink.rel -> led_blink.ihx (load in Proteus/Keil/board)
; Hardware: 11.0592 MHz crystal (1 machine cycle = 12 clocks = 1.085 us),
;           LEDs on P1.0-P1.7 through resistors (LED on when the pin is 0).

        .area CSEG (ABS,CODE)
        .org  0x0000          ; reset vector: execution starts here
        ljmp  main            ; jump over the interrupt vector area
        .org  0x0030          ; first address after the vector table
main:   mov   P1,#0x00        ; all pins low -> all LEDs ON (active-low wiring)
loop:   mov   r7,#250         ; 250 ms
        acall delay_ms
        mov   r7,#250         ; another 250 ms -> 500 ms total
        acall delay_ms
        mov   a,P1            ; read the port latch ...
        cpl   a               ; ... invert every bit ...
        mov   P1,a            ; ... and write it back: LEDs toggle
        sjmp  loop            ; forever (embedded programs never end)

; delay_ms: waits about R7 milliseconds (R7 = 1..255). Uses R5, R6.
; inner: 114 x DJNZ (2 cycles) = 228 cycles; x4 + overhead = 924 cycles = 1.003 ms
delay_ms:
        mov   r6,#4           ; 1 cycle
1$:     mov   r5,#114         ; 1 cycle
2$:     djnz  r5,2$           ; 2 cycles x 114
        djnz  r6,1$           ; 2 cycles
        djnz  r7,delay_ms     ; repeat for each millisecond
        ret
