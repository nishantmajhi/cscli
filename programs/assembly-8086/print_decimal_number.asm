; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: displaying a 16-bit number in decimal (signed and unsigned)
; DOS can only print characters, so the number is divided by 10 repeatedly;
; remainders (digits) are pushed on the stack and popped in reverse order.
; Build: masm print_decimal_number.asm; link print_decimal_number.obj; run it
; Output: Unsigned: 65535 / Signed: -1234 / Zero: 0

.MODEL SMALL
.STACK 100h
.DATA
m1      DB 'Unsigned: $'
m2      DB 0Dh, 0Ah, 'Signed  : $'
m3      DB 0Dh, 0Ah, 'Zero    : $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, m1
        CALL PUTS
        MOV  AX, 65535        ; FFFFh viewed as unsigned
        CALL PRINT_UNSIGNED
        LEA  DX, m2
        CALL PUTS
        MOV  AX, -1234        ; stored as 2's complement FB2Eh
        CALL PRINT_SIGNED
        LEA  DX, m3
        CALL PUTS
        XOR  AX, AX
        CALL PRINT_UNSIGNED   ; must still print one digit, "0"
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; PUTS: prints the '$'-terminated string at DS:DX.
PUTS PROC
        PUSH AX
        MOV  AH, 09h
        INT  21h
        POP  AX
        RET
PUTS ENDP

; PRINT_SIGNED: prints AX as a signed number (-32768 .. 32767).
PRINT_SIGNED PROC
        PUSH AX
        PUSH DX
        OR   AX, AX           ; sets SF from bit 15
        JNS  PS_POS           ; positive -> print as is
        PUSH AX
        MOV  DL, '-'          ; print the minus sign
        MOV  AH, 02h
        INT  21h
        POP  AX
        NEG  AX               ; magnitude = 2's complement of AX
PS_POS: CALL PRINT_UNSIGNED
        POP  DX
        POP  AX
        RET
PRINT_SIGNED ENDP

; PRINT_UNSIGNED: prints AX as an unsigned decimal number (0 .. 65535).
PRINT_UNSIGNED PROC
        PUSH AX               ; save every register we change
        PUSH BX
        PUSH CX
        PUSH DX
        MOV  BX, 10           ; divisor
        XOR  CX, CX           ; CX = digit count
PU_DIV: XOR  DX, DX           ; DX:AX / BX needs DX = 0 for a 16-bit dividend
        DIV  BX               ; AX = quotient, DX = remainder (next digit)
        PUSH DX               ; digits come out least significant first
        INC  CX
        OR   AX, AX           ; quotient zero yet?
        JNZ  PU_DIV
PU_OUT: POP  DX               ; most significant digit first
        ADD  DL, '0'          ; digit -> ASCII
        MOV  AH, 02h
        INT  21h
        LOOP PU_OUT           ; CX = CX - 1, repeat while CX != 0
        POP  DX
        POP  CX
        POP  BX
        POP  AX
        RET
PRINT_UNSIGNED ENDP
END MAIN
