; Course: CSC487 Embedded Systems Programming
; Lab: GPIO programming (LCD) - static and scrolling messages on a 16x2 LCD
; Line 1 shows a fixed title; then a long message on line 2 scrolls by using
; the "shift display left" command (18h) after writing it into DDRAM (40 chars/line).
; Assembler: sdas8051. Build: sdas8051 -los emb_lcd_message.asm && sdld -i emb_lcd_message.rel
; Hardware: LCD D0-D7 = P1, RS = P2.0, RW = P2.1, EN = P2.2; 11.0592 MHz.

RS      = P2.0
RW      = P2.1
EN      = P2.2
LCDDATA = P1

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   acall lcd_init
        mov   a,#0x80         ; line 1
        acall lcd_cmd
        mov   dptr,#title
        acall lcd_str
        mov   a,#0xC0         ; line 2
        acall lcd_cmd
        mov   dptr,#scroll
        acall lcd_str
loop:   mov   r3,#24          ; shift 24 positions (40-char line - 16 visible)
shift:  mov   a,#0x18         ; shift the whole display left by one
        acall lcd_cmd
        mov   r7,#250         ; scrolling speed
        acall delay_ms
        djnz  r3,shift
        mov   a,#0x02         ; return home: undo all shifts
        acall lcd_cmd
        mov   r7,#250
        acall delay_ms
        sjmp  loop

; ---------------- LCD driver (8-bit mode, delays instead of busy flag) ----------------
lcd_init:
        mov   r7,#20          ; > 15 ms after power-up
        acall delay_ms
        mov   a,#0x38         ; 8-bit, 2 lines, 5x7
        acall lcd_cmd
        mov   a,#0x0C         ; display on, cursor off
        acall lcd_cmd
        mov   a,#0x06         ; increment cursor
        acall lcd_cmd
        mov   a,#0x01         ; clear
        acall lcd_cmd
        ret

lcd_cmd:                      ; send command in A
        clr   RS
        sjmp  lcd_wr
lcd_data:                     ; send character in A
        setb  RS
lcd_wr: mov   LCDDATA,a
        clr   RW
        setb  EN              ; latch on the falling edge of EN
        nop
        clr   EN
        mov   r7,#2           ; wait for the LCD to finish
        acall delay_ms
        ret

lcd_str:                      ; print 0-terminated string at DPTR
        clr   a
        movc  a,@a+dptr
        jz    9$
        acall lcd_data
        inc   dptr
        sjmp  lcd_str
9$:     ret

delay_ms:                     ; about R7 ms (uses R5, R6)
        mov   r6,#4
8$:     mov   r5,#114
7$:     djnz  r5,7$
        djnz  r6,8$
        djnz  r7,delay_ms
        ret

title:  .asciz " Embedded Lab   "
scroll: .asciz "GPIO: LED, LCD, Keypad, Buzzer - CSC487"
