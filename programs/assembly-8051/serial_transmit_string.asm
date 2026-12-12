; Course: CSC335 Microprocessor Based Design
; Unit 4: Serial communication - transmitting a string at 9600 baud
; Timer 1 in mode 2 generates the baud rate: TH1 = -3 (FDh) gives
; 11.0592 MHz / 12 / 32 / 3 = 9600 baud. SCON = 50h: mode 1 (8-bit UART), REN=1.
; Each byte goes into SBUF; TI = 1 when it has been shifted out.
; Assembler: sdas8051. Build: sdas8051 -los serial_transmit_string.asm && sdld -i serial_transmit_string.rel
; Hardware: TXD (P3.1) via MAX232 to a PC terminal (or Proteus virtual terminal), 9600 8N1.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   TMOD,#0x20      ; Timer 1, mode 2 (auto-reload) for baud rate
        mov   TH1,#0xFD       ; 9600 baud with 11.0592 MHz
        mov   SCON,#0x50      ; serial mode 1, receiver enabled
        setb  TR1             ; start the baud-rate timer
again:  mov   dptr,#msg       ; DPTR -> message in code memory
next:   clr   a
        movc  a,@a+dptr       ; fetch a character
        jz    done            ; 0 marks the end of the string
        acall send            ; transmit it
        inc   dptr
        sjmp  next
done:   mov   r7,#0           ; crude pause before repeating
1$:     mov   r6,#0
2$:     djnz  r6,2$
        djnz  r7,1$
        sjmp  again

; send: transmits the byte in A and waits until it has gone.
send:   mov   SBUF,a          ; writing SBUF starts transmission
        jnb   TI,.            ; wait for the transmit-complete flag
        clr   TI              ; clear it for the next byte
        ret

msg:    .ascii "Hello from 8051 at 9600 baud"
        .db   0x0D, 0x0A, 0   ; CR, LF, end marker
