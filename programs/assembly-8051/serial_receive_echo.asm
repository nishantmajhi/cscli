; Course: CSC335 Microprocessor Based Design
; Unit 4: Serial communication - receiving bytes (polling RI) and echoing them
; Every character typed on the PC is received, shown on P1 (LEDs) and sent
; back; lowercase letters are echoed in uppercase to prove the 8051 did it.
; Assembler: sdas8051. Build: sdas8051 -los serial_receive_echo.asm && sdld -i serial_receive_echo.rel
; Hardware: 11.0592 MHz; RXD/TXD via MAX232 to a PC terminal at 9600 8N1; LEDs on P1.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   TMOD,#0x20      ; Timer 1 mode 2
        mov   TH1,#0xFD       ; 9600 baud
        mov   SCON,#0x50      ; mode 1, REN = 1 (receive enabled)
        setb  TR1
loop:   jnb   RI,.            ; wait until a byte has been received
        mov   a,SBUF          ; read it
        clr   RI              ; ready for the next byte
        mov   P1,a            ; show the ASCII code on the LEDs
        cjne  a,#'a,1$        ; is it >= 'a' ? (CJNE sets CY if A < 'a')
1$:     jc    send            ; below 'a': echo unchanged
        cjne  a,#'z+1,2$      ; is it <= 'z' ?
2$:     jnc   send            ; above 'z': unchanged
        clr   ACC.5           ; lowercase -> uppercase (clear bit 5)
send:   mov   SBUF,a          ; echo
        jnb   TI,.
        clr   TI
        sjmp  loop
