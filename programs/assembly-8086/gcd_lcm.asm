; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: GCD (Euclid's algorithm with DIV) and LCM
; gcd(a, b): repeat r = a mod b, a = b, b = r until b = 0.
; lcm(a, b) = (a / gcd) x b, dividing first to avoid overflow.
; Build: masm gcd_lcm.asm; link gcd_lcm.obj; gcd_lcm
; Output: GCD of 84 and 36 = 12, LCM = 252

.MODEL SMALL
.STACK 100h
.DATA
a       DW 84
b       DW 36
m1      DB 'GCD of 84 and 36 = $'
m2      DB 0Dh, 0Ah, 'LCM of 84 and 36 = $'
g       DW ?
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  AX, a
        MOV  BX, b
GCDLP:  CMP  BX, 0
        JE   GCDEND           ; b = 0 -> a is the gcd
        XOR  DX, DX
        DIV  BX               ; DX = a mod b
        MOV  AX, BX           ; a = b
        MOV  BX, DX           ; b = remainder
        JMP  GCDLP
GCDEND: MOV  g, AX
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        MOV  AX, g
        CALL PRINT_NUM
        MOV  AX, a
        XOR  DX, DX
        DIV  g                ; AX = a / gcd (memory operand for DIV)
        MUL  b                ; AX = (a / gcd) x b
        PUSH AX
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        POP  AX
        CALL PRINT_NUM
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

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
