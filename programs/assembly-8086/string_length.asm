; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: string operations - length of a string read from the keyboard
; Counts characters up to the CR (0Dh) that terminates the input, instead of
; using the count byte DOS supplies, to show a scanning loop. Also finds the
; length of a fixed string with REPNE SCASB.
; Build: masm string_length.asm; link string_length.obj; string_length
; Input: a line of text (max 80 characters).

.MODEL SMALL
.STACK 100h
.DATA
prompt  DB 'Enter a string: $'
m1      DB 0Dh, 0Ah, 'Length (loop)        = $'
m2      DB 0Dh, 0Ah, 'Length of "Kathmandu" with SCASB = $'
buf     DB 80, ?, 81 DUP(?)   ; max, count, characters
fixed   DB 'Kathmandu', 0     ; zero-terminated string
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  ES, AX           ; string instructions use ES:DI
        LEA  DX, prompt
        MOV  AH, 09h
        INT  21h
        LEA  DX, buf
        MOV  AH, 0Ah
        INT  21h
; ---- method 1: walk until CR ----
        LEA  SI, buf+2        ; first character
        XOR  CX, CX           ; length = 0
CNT:    CMP  BYTE PTR [SI], 0Dh
        JE   CNTEND           ; reached the Enter key
        INC  CX
        INC  SI
        JMP  CNT
CNTEND: LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        MOV  AX, CX
        CALL PRINT_NUM
; ---- method 2: REPNE SCASB looks for the 0 terminator ----
        LEA  DI, fixed
        MOV  AL, 0            ; byte to search for
        MOV  CX, 0FFFFh       ; "unlimited" count
        CLD                   ; DF = 0: DI increments
        REPNE SCASB           ; compare AL with ES:[DI], DI++, CX--, until equal
        NOT  CX               ; CX = FFFFh - (length+1)  ->  NOT gives length+1
        DEC  CX               ; exclude the terminator
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        MOV  AX, CX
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
