; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Programming - reading input ports and single-bit tests
; Port 2 is used as input (write 1s to it first), its value is copied to the
; LEDs on P1. Switch P3.2 selects inverted display; JB/JNB test single bits.
; Assembler: sdas8051. Build: sdas8051 -los switch_to_led.asm && sdld -i switch_to_led.rel
; Hardware: 8 DIP switches on P2 (to ground, pull-ups), LEDs on P1,
;           push button on P3.2 (pressed = 0).

INVERT  = P3.2                ; bit name for the mode switch

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   P2,#0xFF        ; writing 1s makes P2 pins inputs (quasi-bidirectional)
        setb  INVERT          ; the same for the single input pin P3.2
loop:   mov   a,P2            ; read the switches
        jb    INVERT,show     ; button not pressed (pin = 1)? show as is
        cpl   a               ; pressed: show the inverted value
show:   mov   P1,a            ; drive the LEDs
        sjmp  loop
