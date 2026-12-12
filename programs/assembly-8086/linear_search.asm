; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: arrays - linear search for a word with REPNE SCASW
; SCASW compares AX with ES:[DI] and advances DI by 2. After REPNE stops,
; ZF = 1 means found; the position is computed from the remaining count CX.
; Build: masm linear_search.asm; link linear_search.obj; linear_search
; Input: a number to search for, e.g. 77 -> found at position 5

.MODEL SMALL
.STACK 100h
.DATA
arr     DW 10, 25, 33, 48, 77, 91, 120, 256
n       EQU 8
prompt  DB 'Array: 10 25 33 48 77 91 120 256', 0Dh, 0Ah
        DB 'Number to search: $'
mfound  DB 0Dh, 0Ah, 'Found at position $'
mnot    DB 0Dh, 0Ah, 'Not found.$'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  ES, AX
        LEA  DX, prompt
        MOV  AH, 09h
        INT  21h
        CALL READ_NUM         ; key in AX
        LEA  DI, arr
        MOV  CX, n
        CLD
        REPNE SCASW           ; scan until AX = ES:[DI] or CX = 0
        JNE  NOTF             ; ZF = 0 -> not in the array
        MOV  AX, n
        SUB  AX, CX           ; position (1-based) = n - remaining count
        PUSH AX
        LEA  DX, mfound
        MOV  AH, 09h
        INT  21h
        POP  AX
        CALL PRINT_NUM
        JMP  QUIT
NOTF:   LEA  DX, mnot
        MOV  AH, 09h
        INT  21h
QUIT:   MOV  AX, 4C00h
        INT  21h
MAIN ENDP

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
