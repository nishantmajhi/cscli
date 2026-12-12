; Course: CSC167 Microprocessor
; Lab: base conversion on the 8086 - decimal input shown in binary, octal, hex
; Binary uses SHL to move each bit into CF; octal/hex use repeated division
; (a general base-b printer). Hex digits above 9 map to 'A'-'F'.
; Build: masm number_base_conversion.asm; link number_base_conversion.obj; run it
; Input: a decimal number 0-65535, e.g. 2079 -> 0000100000011111, 4037, 81F

.MODEL SMALL
.STACK 100h
.DATA
prompt  DB 'Enter a decimal number: $'
mb      DB 0Dh, 0Ah, 'Binary      : $'
mo      DB 0Dh, 0Ah, 'Octal       : $'
mh      DB 0Dh, 0Ah, 'Hexadecimal : $'
num     DW ?
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, prompt
        MOV  AH, 09h
        INT  21h
        CALL READ_NUM
        MOV  num, AX
; ---- binary: 16 bits, MSB first ----
        LEA  DX, mb
        MOV  AH, 09h
        INT  21h
        MOV  BX, num
        MOV  CX, 16
BINLP:  SHL  BX, 1            ; MSB -> CF
        MOV  DL, '0'
        ADC  DL, 0            ; DL = '0' + CF
        MOV  AH, 02h
        INT  21h
        LOOP BINLP
; ---- octal ----
        LEA  DX, mo
        MOV  AH, 09h
        INT  21h
        MOV  AX, num
        MOV  BX, 8
        CALL PRINT_BASE
; ---- hexadecimal ----
        LEA  DX, mh
        MOV  AH, 09h
        INT  21h
        MOV  AX, num
        MOV  BX, 16
        CALL PRINT_BASE
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; PRINT_BASE: prints AX in base BX (2..16).
PRINT_BASE PROC
        XOR  CX, CX
PB_DIV: XOR  DX, DX
        DIV  BX               ; DX = next digit (least significant first)
        PUSH DX
        INC  CX
        OR   AX, AX
        JNZ  PB_DIV
PB_OUT: POP  DX
        ADD  DL, '0'
        CMP  DL, '9'
        JBE  PB_PR
        ADD  DL, 7            ; 10..15 -> 'A'..'F'
PB_PR:  MOV  AH, 02h
        INT  21h
        LOOP PB_OUT
        RET
PRINT_BASE ENDP

; READ_NUM: reads decimal digits until Enter, value returned in AX.
READ_NUM PROC
        PUSH BX
        PUSH CX
        PUSH DX
        XOR  BX, BX
RN_LP:  MOV  AH, 01h
        INT  21h
        CMP  AL, 0Dh
        JE   RN_END
        CMP  AL, '0'
        JB   RN_LP
        CMP  AL, '9'
        JA   RN_LP
        SUB  AL, '0'
        MOV  CL, AL
        MOV  CH, 0
        MOV  AX, 10
        MUL  BX
        ADD  AX, CX
        MOV  BX, AX
        JMP  RN_LP
RN_END: MOV  AX, BX
        POP  DX
        POP  CX
        POP  BX
        RET
READ_NUM ENDP
END MAIN
