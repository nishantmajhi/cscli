; Course: CSC487 Embedded Systems Programming
; Lab: GPIO programming (keypad, LCD, buzzer, LED) - 4-digit password lock
; Digits typed on the keypad are stored in RAM and shown as '*'. After four
; digits they are compared with the stored code ("2079"): correct -> LED
; (door relay) on for 3 s and "ACCESS GRANTED"; wrong -> long buzzer beep.
; Assembler: sdas8051. Build: sdas8051 -los emb_keypad_password.asm && sdld -i emb_keypad_password.rel
; Hardware: LCD D0-D7 = P1, RS = P2.0, RW = P2.1, EN = P2.2; keypad on P3
;           (rows P3.0-3.3, columns P3.4-3.7); buzzer P2.7; LED/relay P2.6.

RS      = P2.0
RW      = P2.1
EN      = P2.2
LCDDATA = P1
KEYPORT = P3
BUZZ    = P2.7
DOOR    = P2.6
ENTRY   = 0x40                ; RAM 40h-43h: digits typed by the user

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   clr   BUZZ
        clr   DOOR
        acall lcd_init
start:  mov   a,#0x01         ; clear the display
        acall lcd_cmd
        mov   dptr,#prompt
        acall lcd_str
        mov   a,#0xC6         ; line 2, column 6 for the stars
        acall lcd_cmd
        mov   r0,#ENTRY       ; R0 -> where the next digit is stored
getd:   acall get_key         ; A = ASCII key (get_key does not use R0)
        mov   @r0,a           ; store it
        mov   a,#'*
        acall lcd_data        ; show a star instead of the digit
        inc   r0
        cjne  r0,#ENTRY+4,getd ; four digits?
; ---- compare with the stored password ----
        mov   r0,#ENTRY
        mov   dptr,#secret
        mov   r4,#0           ; index
cmp:    mov   a,r4
        movc  a,@a+dptr       ; expected digit
        xrl   a,@r0           ; 0 if equal
        jnz   wrong
        inc   r0
        inc   r4
        cjne  r4,#4,cmp
; ---- correct ----
        mov   a,#0x01
        acall lcd_cmd
        mov   dptr,#okmsg
        acall lcd_str
        setb  DOOR            ; open the door (LED/relay)
        mov   r4,#12          ; 12 x 250 ms = 3 s
1$:     mov   r7,#250
        acall delay_ms
        djnz  r4,1$
        clr   DOOR
        sjmp  start
; ---- wrong ----
wrong:  mov   a,#0x01
        acall lcd_cmd
        mov   dptr,#badmsg
        acall lcd_str
        setb  BUZZ            ; 1 s warning beep
        mov   r4,#4
2$:     mov   r7,#250
        acall delay_ms
        djnz  r4,2$
        clr   BUZZ
        sjmp  start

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

prompt: .asciz "Enter password:"
okmsg:  .asciz "ACCESS GRANTED"
badmsg: .asciz "WRONG PASSWORD"
secret: .ascii "2079"
