; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: 8086 arithmetic - 8-bit, 16-bit and 32-bit add/subtract
; ADD/SUB for the low part, ADC/SBB to propagate carry/borrow to the high part.
; Results are printed in decimal.
; Build: masm add_sub_8_16bit.asm; link add_sub_8_16bit.obj; add_sub_8_16bit
; Output: 200+100=300, 5000-7000=-2000, 70000+80000=150000 (32-bit, via ADC)

.MODEL SMALL
.STACK 100h
.DATA
a8      DB 200
b8      DB 100
a16     DW 5000
b16     DW 7000
a32     DD 70000              ; 32-bit operands: low word first in memory
b32     DD 80000
sum32   DD ?
m1      DB '8-bit  200 + 100     = $'
m2      DB 0Dh, 0Ah, '16-bit 5000 - 7000   = $'
m3      DB 0Dh, 0Ah, '32-bit 70000 + 80000 = $'
m4      DB 0Dh, 0Ah, '        (high word, low word in hex) = $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
; 8-bit addition: 200 + 100 = 300 does not fit in 8 bits -> CF = 1
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        MOV  AL, a8
        ADD  AL, b8           ; AL = 2Ch (44), CF = 1
        MOV  AH, 0
        ADC  AH, 0            ; AH = carry -> AX = 012Ch = 300
        CALL PRINT_SIGNED
; 16-bit subtraction with a negative result
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        MOV  AX, a16
        SUB  AX, b16          ; AX = -2000 (F830h), CF = 1 (borrow), SF = 1
        CALL PRINT_SIGNED
; 32-bit addition with ADC
        LEA  DX, m3
        MOV  AH, 09h
        INT  21h
        MOV  AX, WORD PTR a32     ; low word of a32
        MOV  DX, WORD PTR a32+2   ; high word of a32
        ADD  AX, WORD PTR b32     ; add low words, CF = carry
        ADC  DX, WORD PTR b32+2   ; add high words + carry
        MOV  WORD PTR sum32, AX
        MOV  WORD PTR sum32+2, DX ; sum32 = 150000 = 000249F0h
        PUSH AX
        PUSH DX
        LEA  DX, m4
        MOV  AH, 09h
        INT  21h
        POP  AX                   ; high word
        CALL PRINT_HEX
        MOV  DL, ' '
        MOV  AH, 02h
        INT  21h
        POP  AX                   ; low word
        CALL PRINT_HEX
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; PRINT_HEX: prints AX as 4 hex digits.
PRINT_HEX PROC
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        MOV  BX, AX
        MOV  CX, 4            ; 4 nibbles
PH_NXT: PUSH CX
        MOV  CL, 4
        ROL  BX, CL           ; bring the top nibble to the bottom
        POP  CX
        MOV  DL, BL
        AND  DL, 0Fh
        ADD  DL, '0'
        CMP  DL, '9'
        JBE  PH_OUT
        ADD  DL, 7            ; 'A'..'F'
PH_OUT: MOV  AH, 02h
        INT  21h
        LOOP PH_NXT
        POP  DX
        POP  CX
        POP  BX
        POP  AX
        RET
PRINT_HEX ENDP

; PRINT_SIGNED: prints AX as a signed decimal number.
PRINT_SIGNED PROC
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
