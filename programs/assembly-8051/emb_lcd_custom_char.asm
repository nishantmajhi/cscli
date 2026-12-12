; Course: CSC487 Embedded Systems Programming
; Lab: GPIO programming (LCD) - defining custom characters in CGRAM
; Command 40h sets the CGRAM address; 8 bytes (one per pixel row, 5 bits
; wide) define each character. Characters 0-2 (heart, bell, smiley) are then
; printed by writing codes 00h-02h like normal ASCII.
; Assembler: sdas8051. Build: sdas8051 -los emb_lcd_custom_char.asm && sdld -i emb_lcd_custom_char.rel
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
        mov   a,#0x40         ; set CGRAM address 0 (character 0, row 0)
        acall lcd_cmd
        mov   dptr,#glyphs
        mov   r2,#24          ; 3 characters x 8 rows
1$:     clr   a
        movc  a,@a+dptr
        acall lcd_data        ; data writes go to CGRAM, auto-increment
        inc   dptr
        djnz  r2,1$
        mov   a,#0x80         ; back to DDRAM (line 1) to display text
        acall lcd_cmd
        mov   dptr,#text
        acall lcd_str
        mov   a,#0xC4         ; line 2, column 4
        acall lcd_cmd
        mov   r2,#0           ; print custom chars 0, 1, 2 with spaces
2$:     mov   a,r2
        acall lcd_data
        mov   a,#0x20         ; space
        acall lcd_data
        inc   r2
        cjne  r2,#3,2$
        sjmp  .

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

glyphs: .db   0x00, 0x0A, 0x1F, 0x1F, 0x0E, 0x04, 0x00, 0x00   ; heart
        .db   0x04, 0x0E, 0x0E, 0x0E, 0x1F, 0x00, 0x04, 0x00   ; bell
        .db   0x00, 0x0A, 0x00, 0x00, 0x11, 0x0E, 0x00, 0x00   ; smiley
text:   .asciz "Custom chars:"
