; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: 8086 multiplication and division, unsigned and signed
; MUL/DIV treat operands as unsigned, IMUL/IDIV as signed (2's complement).
;   8-bit : AL x src -> AX            AX / src -> AL quotient, AH remainder
;   16-bit: AX x src -> DX:AX         DX:AX / src -> AX quotient, DX remainder
; Before a signed 16-bit IDIV, CWD sign-extends AX into DX.
; Build: masm multiply_divide.asm; link multiply_divide.obj; multiply_divide

.MODEL SMALL
.STACK 100h
.DATA
m1      DB 'MUL  8-bit  25 x 12        = $'
m2      DB 0Dh, 0Ah, 'MUL  16-bit 300 x 200      = DX:AX hex $'
m3      DB 0Dh, 0Ah, 'IMUL 8-bit  -7 x 9         = $'
m4      DB 0Dh, 0Ah, 'DIV  8-bit  250 / 7        = $'
m5      DB 0Dh, 0Ah, 'IDIV 16-bit -1000 / 33     = $'
mr      DB ' remainder $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
; ---- unsigned 8-bit multiply ----
        LEA  DX, m1
        CALL PUTS
        MOV  AL, 25
        MOV  BL, 12
        MUL  BL               ; AX = AL x BL = 300
        CALL PRINT_SIGNED
; ---- unsigned 16-bit multiply: result needs 32 bits ----
        LEA  DX, m2
        CALL PUTS
        MOV  AX, 300
        MOV  BX, 200
        MUL  BX               ; DX:AX = 60000 = 0000EA60h
        PUSH AX
        MOV  AX, DX
        CALL PRINT_HEX        ; high word
        MOV  DL, ':'
        MOV  AH, 02h
        INT  21h
        POP  AX
        CALL PRINT_HEX        ; low word
; ---- signed 8-bit multiply ----
        LEA  DX, m3
        CALL PUTS
        MOV  AL, -7
        MOV  BL, 9
        IMUL BL               ; AX = -63 (sign-extended to 16 bits)
        CALL PRINT_SIGNED
; ---- unsigned 8-bit divide ----
        LEA  DX, m4
        CALL PUTS
        MOV  AX, 250          ; dividend in AX
        MOV  BL, 7
        DIV  BL               ; AL = 35 (quotient), AH = 5 (remainder)
        MOV  CL, AH           ; save the remainder
        MOV  AH, 0            ; AX = quotient
        CALL PRINT_SIGNED
        LEA  DX, mr
        CALL PUTS
        MOV  AL, CL
        MOV  AH, 0
        CALL PRINT_SIGNED
; ---- signed 16-bit divide ----
        LEA  DX, m5
        CALL PUTS
        MOV  AX, -1000
        CWD                   ; DX:AX = -1000 (DX = FFFFh)
        MOV  BX, 33
        IDIV BX               ; AX = -30, DX = -10 (remainder takes the dividend's sign)
        MOV  CX, DX
        CALL PRINT_SIGNED
        LEA  DX, mr
        CALL PUTS
        MOV  AX, CX
        CALL PRINT_SIGNED
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

PUTS PROC                     ; print '$' string at DS:DX
        PUSH AX
        MOV  AH, 09h
        INT  21h
        POP  AX
        RET
PUTS ENDP

PRINT_HEX PROC                ; print AX as 4 hex digits
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        MOV  BX, AX
        MOV  CX, 4
PH_NXT: PUSH CX
        MOV  CL, 4
        ROL  BX, CL
        POP  CX
        MOV  DL, BL
        AND  DL, 0Fh
        ADD  DL, '0'
        CMP  DL, '9'
        JBE  PH_OUT
        ADD  DL, 7
PH_OUT: MOV  AH, 02h
        INT  21h
        LOOP PH_NXT
        POP  DX
        POP  CX
        POP  BX
        POP  AX
        RET
PRINT_HEX ENDP

PRINT_SIGNED PROC             ; print AX as a signed decimal number
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        OR   AX, AX
        JNS  PS_POS
        PUSH AX
        MOV  DL, '-'
        MOV  AH, 02h
        INT  21h
        POP  AX
        NEG  AX
PS_POS: MOV  BX, 10
        XOR  CX, CX
PS_DIV: XOR  DX, DX
        DIV  BX
        PUSH DX
        INC  CX
        OR   AX, AX
        JNZ  PS_DIV
PS_OUT: POP  DX
        ADD  DL, '0'
        MOV  AH, 02h
        INT  21h
        LOOP PS_OUT
        POP  DX
        POP  CX
        POP  BX
        POP  AX
        RET
PRINT_SIGNED ENDP
END MAIN
