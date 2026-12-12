; Course: CSC335 Microprocessor Based Design
; Unit 4/Lab: interfacing a 16x2 character LCD (HD44780) in 8-bit mode
; Commands (RS = 0): 38h = 8-bit, 2 lines, 5x7; 0Ch = display on, cursor off;
; 01h = clear; 06h = auto-increment; 80h/C0h = start of line 1/line 2.
; Data (RS = 1) are ASCII codes. EN must pulse high->low to latch each byte.
; Assembler: sdas8051. Build: sdas8051 -los lcd_16x2_8bit.asm && sdld -i lcd_16x2_8bit.rel
; Hardware: LCD D0-D7 = P1, RS = P2.0, RW = P2.1 (write = 0), EN = P2.2; 11.0592 MHz.

RS      = P2.0
RW      = P2.1
EN      = P2.2
LCDDATA = P1

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   r7,#20          ; wait > 15 ms after power-up
        acall delay_ms
        mov   a,#0x38         ; function set: 8-bit, 2 lines, 5x7 dots
        acall lcd_cmd
        mov   a,#0x0C         ; display ON, cursor OFF
        acall lcd_cmd
        mov   a,#0x01         ; clear display
        acall lcd_cmd
        mov   a,#0x06         ; entry mode: move cursor right
        acall lcd_cmd
        mov   a,#0x80         ; cursor to line 1, column 0
        acall lcd_cmd
        mov   dptr,#line1
        acall lcd_str
        mov   a,#0xC0         ; cursor to line 2, column 0
        acall lcd_cmd
        mov   dptr,#line2
        acall lcd_str
        sjmp  .               ; text stays on the display

; lcd_cmd: sends the command in A (RS = 0)
lcd_cmd:
        mov   LCDDATA,a
        clr   RS              ; RS = 0 -> instruction register
        clr   RW              ; write
        setb  EN              ; EN high ...
        nop
        clr   EN              ; ... then low: the LCD latches the byte
        mov   r7,#2           ; commands need up to 1.64 ms (clear/home)
        acall delay_ms
        ret

; lcd_data: sends the character in A (RS = 1)
lcd_data:
        mov   LCDDATA,a
        setb  RS              ; RS = 1 -> data register
        clr   RW
        setb  EN
        nop
        clr   EN
        mov   r7,#1           ; > 40 us per character
        acall delay_ms
        ret

; lcd_str: prints the 0-terminated string at DPTR
lcd_str:
        clr   a
        movc  a,@a+dptr
        jz    1$              ; end of string
        acall lcd_data
        inc   dptr
        sjmp  lcd_str
1$:     ret

; delay_ms: about R7 milliseconds
delay_ms:
        mov   r6,#4
1$:     mov   r5,#114
2$:     djnz  r5,2$
        djnz  r6,1$
        djnz  r7,delay_ms
        ret

line1:  .asciz "  CSIT  8051    "
line2:  .asciz "LCD 8-bit mode  "
