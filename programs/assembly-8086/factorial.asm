; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: factorial - iterative loop and recursive procedure
; Iterative: AX = AX x CX for CX = n down to 1. Recursive: FACT calls itself,
; using the stack to remember each n. 8! = 40320 is the largest 16-bit result.
; Build: masm factorial.asm; link factorial.obj; factorial
; Input: a single digit 0-8.  Example: 6 -> 720

.MODEL SMALL
.STACK 200h               ; recursion needs a little more stack
.DATA
prompt  DB 'Enter n (0-8): $'
m1      DB 0Dh, 0Ah, 'n! (loop)      = $'
m2      DB 0Dh, 0Ah, 'n! (recursion) = $'
bad     DB 0Dh, 0Ah, 'Please enter a digit from 0 to 8.$'
n       DW ?
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, prompt
        MOV  AH, 09h
        INT  21h
        MOV  AH, 01h          ; read one digit
        INT  21h
        SUB  AL, '0'          ; ASCII -> value
        CMP  AL, 8
        JA   INVALID          ; unsigned test also rejects characters below '0'
        MOV  AH, 0
        MOV  n, AX
; ---- iterative ----
        MOV  CX, AX           ; CX = n
        MOV  AX, 1            ; result = 1
        JCXZ ITDONE           ; 0! = 1
ITLP:   MUL  CX               ; DX:AX = AX x CX (DX stays 0 for n <= 8)
        LOOP ITLP
ITDONE: LEA  DX, m1
        PUSH AX
        MOV  AH, 09h
        INT  21h
        POP  AX
        CALL PRINT_NUM
; ---- recursive ----
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        MOV  AX, n
        CALL FACT
        CALL PRINT_NUM
        JMP  QUIT
INVALID:LEA  DX, bad
        MOV  AH, 09h
        INT  21h
QUIT:   MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; FACT: AX = AX! (recursive).  fact(n) = 1 if n <= 1, else n x fact(n-1)
FACT PROC
        CMP  AX, 1
        JA   RECURSE
        MOV  AX, 1            ; base case
        RET
RECURSE:PUSH AX               ; remember n on the stack
        DEC  AX
        CALL FACT             ; AX = (n-1)!
        POP  BX               ; BX = n
        MUL  BX               ; AX = n x (n-1)!
        RET
FACT ENDP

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
