; Course: CSC335 Microprocessor Based Design
; Unit 4/Lab: 16x2 LCD in 4-bit mode (saves four port pins)
; Only D4-D7 are connected. Each byte is sent as two nibbles, high first.
; Initialisation: 33h, 32h put the LCD into 4-bit mode, then 28h = 4-bit,
; 2 lines, 5x7. Also prints a number (0-255) in decimal with DIV AB.
; Assembler: sdas8051. Build: sdas8051 -los lcd_16x2_4bit.asm && sdld -i lcd_16x2_4bit.rel
; Hardware: LCD D4-D7 = P2.4-P2.7, RS = P2.0, RW = P2.1 (0), EN = P2.2.

RS      = P2.0
RW      = P2.1
EN      = P2.2

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   r7,#20
        acall delay_ms        ; power-up wait
        mov   a,#0x33         ; 8-bit mode twice (reset sequence) ...
        acall lcd_cmd
        mov   a,#0x32         ; ... then switch to 4-bit
        acall lcd_cmd
        mov   a,#0x28         ; 4-bit, 2 lines, 5x7
        acall lcd_cmd
        mov   a,#0x0C         ; display on, cursor off
        acall lcd_cmd
        mov   a,#0x06         ; auto increment
        acall lcd_cmd
        mov   a,#0x01         ; clear
        acall lcd_cmd
        mov   dptr,#msg1
        acall lcd_str
        mov   a,#0xC0         ; line 2
        acall lcd_cmd
        mov   dptr,#msg2
        acall lcd_str
        mov   a,#173          ; a number to print
        acall lcd_num
        sjmp  .

; lcd_num: prints A (0-255) as three decimal digits
lcd_num:
        mov   b,#100
        div   ab              ; A = hundreds, B = rest
        add   a,#'0
        push  b
        acall lcd_data
        pop   b
        mov   a,b
        mov   b,#10
        div   ab              ; A = tens, B = units
        add   a,#'0
        push  b
        acall lcd_data
        pop   b
        mov   a,b
        add   a,#'0
        acall lcd_data
        ret

; lcd_cmd / lcd_data: send A as two nibbles; RS chooses command or data
lcd_cmd:
        clr   RS
        sjmp  lcd_send
lcd_data:
        setb  RS
lcd_send:
        clr   RW
        push  ACC
        anl   a,#0xF0         ; high nibble on P2.4-P2.7
        acall put_nib
        pop   ACC
        swap  a
        anl   a,#0xF0         ; low nibble moved up to P2.4-P2.7
        acall put_nib
        mov   r7,#2
        acall delay_ms
        ret

; put_nib: writes the upper nibble of A to P2.4-P2.7 (keeps P2.0-P2.3) and pulses EN
put_nib:
        anl   P2,#0x0F        ; clear D4-D7, keep RS/RW/EN (ANL on a port
                              ; reads the latch, not the pins)
        orl   P2,a            ; insert the nibble
        setb  EN
        nop
        clr   EN
        ret

lcd_str:
        clr   a
        movc  a,@a+dptr
        jz    1$
        acall lcd_data
        inc   dptr
        sjmp  lcd_str
1$:     ret

delay_ms:
        mov   r6,#4
1$:     mov   r5,#114
2$:     djnz  r5,2$
        djnz  r6,1$
        djnz  r7,delay_ms
        ret

msg1:   .asciz "LCD 4-bit mode"
msg2:   .asciz "Value = "
