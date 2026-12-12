; Course: CSC335 Microprocessor Based Design
; Unit 2: Analog to digital conversion - interfacing the ADC0804
; Conversion: pulse WR low->high to start, wait for INTR to go low (end of
; conversion, ~100 us), then pull RD low to read the 8-bit result on P1.
; The value (0-255 for 0-5 V with Vref/2 open) is shown on LEDs at P0.
; Assembler: sdas8051. Build: sdas8051 -los adc0804_read.asm && sdld -i adc0804_read.rel
; Hardware: ADC0804 D0-D7 = P1, RD = P2.5, WR = P2.6, INTR = P2.7, CS = GND,
;           CLK R/C = 10k/150pF; potentiometer on Vin+; LEDs (with pull-ups) on P0.

ADC_RD   = P2.5
ADC_WR   = P2.6
ADC_INTR = P2.7

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   P1,#0xFF        ; P1 as input (ADC data bus)
        setb  ADC_INTR        ; INTR pin as input
        setb  ADC_RD          ; RD and WR idle high
        setb  ADC_WR
loop:   acall adc_read        ; A <- conversion result
        mov   P0,a            ; display it
        sjmp  loop

; adc_read: starts a conversion and returns the result in A
adc_read:
        clr   ADC_WR          ; WR low ...
        nop
        setb  ADC_WR          ; ... low-to-high edge starts the conversion
        jb    ADC_INTR,.      ; wait for INTR = 0 (end of conversion)
        clr   ADC_RD          ; RD low: ADC puts the data on its outputs
        nop
        mov   a,P1            ; read the digital value
        setb  ADC_RD          ; RD high again (outputs float, INTR resets)
        ret
