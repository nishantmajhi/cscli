; Course: CSC487 Embedded Systems Programming
; Lab: GPIO programming (keypad + LCD + buzzer) - type on a 4x4 keypad, see it on the LCD
; Each key is scanned, debounced and echoed on line 2 of the LCD with a
; buzzer click; '*' clears the line, and after 16 characters it wraps.
; Assembler: sdas8051. Build: sdas8051 -los emb_keypad_lcd.asm && sdld -i emb_keypad_lcd.rel
; Hardware: LCD D0-D7 = P1, RS = P2.0, RW = P2.1, EN = P2.2; keypad rows on
;           P3.0-P3.3, columns on P3.4-P3.7 (pull-ups); active buzzer on P2.7.

RS      = P2.0
RW      = P2.1
EN      = P2.2
LCDDATA = P1
KEYPORT = P3
BUZZ    = P2.7
COL     = 0x30                ; RAM: current column on line 2

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   clr   BUZZ
        acall lcd_init
        mov   dptr,#title
        acall lcd_str         ; line 1: title
clear2: mov   a,#0xC0         ; line 2, column 0
        acall lcd_cmd
        mov   dptr,#blank
        acall lcd_str         ; erase line 2 with spaces
        mov   a,#0xC0
        acall lcd_cmd
        mov   COL,#0
loop:   acall get_key         ; A = ASCII of the key pressed
        cjne  a,#'*,show
        sjmp  clear2          ; '*' = clear
show:   acall lcd_data        ; print the character
        inc   COL
        mov   a,COL
        cjne  a,#16,loop      ; line full?
        sjmp  clear2          ; yes: start again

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

; ---------------- keypad driver: rows P3.0-P3.3 (out), columns P3.4-P3.7 (in) -------------
; get_key: waits for a key press, debounces it, beeps, waits for release and
; returns its ASCII character in A. Uses R2, R3, R7 (and R5, R6 via delay_ms).
get_key:
        mov   KEYPORT,#0xF0   ; all rows low, columns high (inputs)
        mov   a,KEYPORT
        anl   a,#0xF0
        cjne  a,#0xF0,get_key ; wait until any previous key is released
gk_wait:
        mov   r7,#20
        acall delay_ms        ; 20 ms: poll interval and debounce time
        mov   a,KEYPORT
        anl   a,#0xF0
        cjne  a,#0xF0,gk_scan ; a column went low: a key is down
        sjmp  gk_wait
gk_scan:
        mov   r2,#0           ; index of the first key in the row
        mov   r3,#0xFE        ; drive row 0 low
gk_row: mov   KEYPORT,r3
        mov   a,KEYPORT
        anl   a,#0xF0
        cjne  a,#0xF0,gk_col  ; found the row
        mov   a,r3
        rl    a               ; next row
        mov   r3,a
        mov   a,r2
        add   a,#4
        mov   r2,a
        cjne  r2,#16,gk_row
        sjmp  get_key         ; key vanished (bounce): start again
gk_col: swap  a               ; columns to the low nibble
6$:     rrc   a               ; shift until the 0 bit appears in CY
        jnc   5$
        inc   r2
        sjmp  6$
5$:     setb  BUZZ            ; short key click on the buzzer
        mov   r7,#30
        acall delay_ms
        clr   BUZZ
        mov   a,r2
        mov   dptr,#keychars
        movc  a,@a+dptr       ; index -> ASCII
        ret

keychars:
        .ascii "123A"         ; row 0
        .ascii "456B"         ; row 1
        .ascii "789C"         ; row 2
        .ascii "*0#D"         ; row 3

title:  .asciz "Keypad -> LCD"
blank:  .asciz "                "
