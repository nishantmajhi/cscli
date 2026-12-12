; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: Fibonacci series (first 20 terms) using registers only
; AX and BX hold two consecutive terms; XADD is not on the 8086, so the
; next term is formed with ADD and the window slid with XCHG.
; Build: masm fibonacci.asm; link fibonacci.obj; fibonacci
; Output: 0 1 1 2 3 5 8 13 21 34 55 89 144 233 377 610 987 1597 2584 4181

.MODEL SMALL
.STACK 100h
.DATA
m1      DB 'Fibonacci series: $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        MOV  AX, 0            ; F(0)
        MOV  BX, 1            ; F(1)
        MOV  CX, 20           ; number of terms
FIB:    CALL PRINT_NUM        ; print current term (AX)
        PUSH AX
        MOV  DL, ' '
        MOV  AH, 02h
        INT  21h
        POP  AX
        ADD  AX, BX           ; AX = F(i) + F(i+1) = F(i+2)
        XCHG AX, BX           ; AX = F(i+1), BX = F(i+2)
        LOOP FIB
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
