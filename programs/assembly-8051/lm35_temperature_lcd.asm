; Course: CSC335 Microprocessor Based Design
; Unit 2: Sensors - LM35 temperature sensor via ADC0804, shown on a 16x2 LCD
; LM35 gives 10 mV/degC. With Vref/2 = 1.28 V the ADC step is 10 mV, so the
; ADC reading equals the temperature in degC directly (0-150).
; The reading is converted to decimal with DIV AB and refreshed every 0.5 s;
; P3.0 turns on a fan/LED relay when the temperature exceeds 40 degC.
; Assembler: sdas8051. Build: sdas8051 -los lm35_temperature_lcd.asm && sdld -i lm35_temperature_lcd.rel
; Hardware: ADC0804 data = P1, RD = P3.5, WR = P3.6, INTR = P3.7, Vref/2 = 1.28 V;
;           LCD data = P2, RS = P3.2, RW = P3.3, EN = P3.4; fan driver on P3.0.

ADC_RD   = P3.5
ADC_WR   = P3.6
ADC_INTR = P3.7
RS       = P3.2
RW       = P3.3
EN       = P3.4
FAN      = P3.0
LIMIT    = 40                 ; degC threshold for the fan

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   P1,#0xFF        ; ADC data as input
        setb  ADC_INTR
        setb  ADC_RD
        setb  ADC_WR
        clr   FAN
        mov   r7,#20
        acall delay_ms
        mov   a,#0x38         ; LCD: 8-bit, 2 lines
        acall lcd_cmd
        mov   a,#0x0C         ; display on, cursor off
        acall lcd_cmd
        mov   a,#0x01         ; clear
        acall lcd_cmd
        mov   dptr,#title
        acall lcd_str         ; line 1: fixed title
loop:   acall adc_read        ; A = temperature in degC
        mov   r3,a            ; keep it
        cjne  a,#LIMIT+1,1$   ; only sets CY: CY = 1 if temp < LIMIT+1
1$:     cpl   c               ; C = 1 if temp > LIMIT
        mov   FAN,c           ; fan on above the limit
        mov   a,#0xC0         ; line 2
        acall lcd_cmd
        mov   dptr,#tlabel
        acall lcd_str         ; "Temp: "
        mov   a,r3
        acall lcd_num         ; three digits
        mov   a,#0xDF         ; degree symbol in the HD44780 font
        acall lcd_data
        mov   a,#'C
        acall lcd_data
        mov   r7,#250
        acall delay_ms
        mov   r7,#250
        acall delay_ms
        sjmp  loop

adc_read:
        clr   ADC_WR          ; start conversion (rising edge of WR)
        nop
        setb  ADC_WR
        jb    ADC_INTR,.      ; wait for end of conversion
        clr   ADC_RD
        nop
        mov   a,P1
        setb  ADC_RD
        ret

; lcd_num: prints A (0-255) as three decimal digits
lcd_num:
        mov   b,#100
        div   ab
        add   a,#'0
        push  b
        acall lcd_data
        pop   b
        mov   a,b
        mov   b,#10
        div   ab
        add   a,#'0
        push  b
        acall lcd_data
        pop   b
        mov   a,b
        add   a,#'0
        acall lcd_data
        ret

lcd_cmd:
        clr   RS
        sjmp  lcd_wr
lcd_data:
        setb  RS
lcd_wr: mov   P2,a
        clr   RW
        setb  EN
        nop
        clr   EN
        mov   r7,#2
        acall delay_ms
        ret

lcd_str:
        clr   a
        movc  a,@a+dptr
        jz    2$
        acall lcd_data
        inc   dptr
        sjmp  lcd_str
2$:     ret

delay_ms:
        mov   r6,#4
3$:     mov   r5,#114
4$:     djnz  r5,4$
        djnz  r6,3$
        djnz  r7,delay_ms
        ret

title:  .asciz "LM35 Thermometer"
tlabel: .asciz "Temp: "
