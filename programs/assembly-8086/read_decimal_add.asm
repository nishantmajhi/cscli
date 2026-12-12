; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: reading multi-digit decimal numbers and adding them
; READ_NUM builds the value digit by digit: value = value x 10 + digit,
; until Enter is pressed. The two numbers, their sum and difference are shown.
; Build: masm read_decimal_add.asm; link read_decimal_add.obj; read_decimal_add
; Input: two unsigned numbers (0-65535), each followed by Enter, e.g. 1234 and 567

.MODEL SMALL
.STACK 100h
.DATA
p1      DB 'Enter first number : $'
p2      DB 0Dh, 0Ah, 'Enter second number: $'
ms      DB 0Dh, 0Ah, 'Sum        = $'
md      DB 0Dh, 0Ah, 'Difference = $'
mneg    DB '-$'
a       DW ?
b       DW ?
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, p1
        MOV  AH, 09h
        INT  21h
        CALL READ_NUM
        MOV  a, AX
        LEA  DX, p2
        MOV  AH, 09h
        INT  21h
        CALL READ_NUM
        MOV  b, AX
        LEA  DX, ms
        MOV  AH, 09h
        INT  21h
        MOV  AX, a
        ADD  AX, b            ; (a sum above 65535 would wrap around: CF = 1)
        CALL PRINT_NUM
        LEA  DX, md
        MOV  AH, 09h
        INT  21h
        MOV  AX, a
        SUB  AX, b
        JNC  POSD             ; no borrow -> a >= b
        NEG  AX               ; |a - b|
        PUSH AX
        LEA  DX, mneg
        MOV  AH, 09h
        INT  21h
        POP  AX
POSD:   CALL PRINT_NUM
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; READ_NUM: reads decimal digits until Enter; returns the value in AX.
; Non-digit keys are ignored.
READ_NUM PROC
        PUSH BX
        PUSH CX
        PUSH DX
        XOR  BX, BX           ; BX = value so far
RN_LP:  MOV  AH, 01h          ; read a key with echo
        INT  21h
        CMP  AL, 0Dh          ; Enter ends the number
        JE   RN_END
        CMP  AL, '0'
        JB   RN_LP            ; ignore non-digits
        CMP  AL, '9'
        JA   RN_LP
        SUB  AL, '0'
        MOV  CL, AL
        MOV  CH, 0            ; CX = digit
        MOV  AX, 10
        MUL  BX               ; AX = value x 10 (DX gets the overflow)
        ADD  AX, CX           ; + digit
        MOV  BX, AX
        JMP  RN_LP
RN_END: MOV  AX, BX
        POP  DX
        POP  CX
        POP  BX
        RET
READ_NUM ENDP

; PRINT_NUM: prints AX as an unsigned decimal number (repeated division by 10).
PRINT_NUM PROC
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        MOV  BX, 10
        XOR  CX, CX           ; digit counter
PN_DIV: XOR  DX, DX
        DIV  BX               ; AX = AX / 10, DX = digit
        PUSH DX
        INC  CX
        OR   AX, AX
        JNZ  PN_DIV
PN_OUT: POP  DX               ; print digits most significant first
        ADD  DL, '0'
        MOV  AH, 02h
        INT  21h
        LOOP PN_OUT
        POP  DX
        POP  CX
        POP  BX
        POP  AX
        RET
PRINT_NUM ENDP
END MAIN
