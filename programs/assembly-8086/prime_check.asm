; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: printing all prime numbers below 100 (trial division)
; For each n, divide by d = 2, 3, ... while d x d <= n; a zero remainder means
; n is composite. Demonstrates nested loops and conditional jumps.
; Build: masm prime_check.asm; link prime_check.obj; prime_check
; Output: 2 3 5 7 11 13 ... 89 97

.MODEL SMALL
.STACK 100h
.DATA
m1      DB 'Primes below 100: $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        MOV  SI, 2            ; SI = candidate n
NEXTN:  MOV  BX, 2            ; BX = trial divisor d
TRY:    MOV  AX, BX
        MUL  BX               ; AX = d x d
        CMP  AX, SI
        JA   PRIME            ; d x d > n: no divisor found -> prime
        MOV  AX, SI
        XOR  DX, DX
        DIV  BX               ; DX = n mod d
        CMP  DX, 0
        JE   NOTPR            ; divisible -> not prime
        INC  BX
        JMP  TRY
PRIME:  MOV  AX, SI
        CALL PRINT_NUM
        MOV  DL, ' '
        MOV  AH, 02h
        INT  21h
NOTPR:  INC  SI
        CMP  SI, 100
        JB   NEXTN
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
