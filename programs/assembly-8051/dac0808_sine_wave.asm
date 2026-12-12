; Course: CSC335 Microprocessor Based Design
; Unit 2: Digital to analog conversion - sine wave from a lookup table
; 32 samples per cycle, value = 128 + 127 x sin(360 x i / 32 degrees),
; precomputed and stored in code memory; the program just outputs them in a
; loop. Changing the per-sample delay changes the frequency.
; Assembler: sdas8051. Build: sdas8051 -los dac0808_sine_wave.asm && sdld -i dac0808_sine_wave.rel
; Hardware: DAC0808 inputs on P1 with an op-amp output stage; oscilloscope.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   dptr,#sine      ; DPTR -> sine table
again:  mov   r2,#0           ; sample index 0..31
next:   mov   a,r2
        movc  a,@a+dptr       ; A = sample
        mov   P1,a            ; to the DAC
        mov   r5,#20          ; small delay between samples (~45 us)
1$:     djnz  r5,1$
        inc   r2
        cjne  r2,#32,next     ; all 32 samples output?
        sjmp  again           ; next cycle

sine:   .db   128, 153, 177, 199, 218, 234, 245, 253    ;   0 ..  79 degrees
        .db   255, 253, 245, 234, 218, 199, 177, 153    ;  90 .. 169
        .db   128, 103,  79,  57,  38,  22,  11,   3    ; 180 .. 259
        .db     1,   3,  11,  22,  38,  57,  79, 103    ; 270 .. 349
