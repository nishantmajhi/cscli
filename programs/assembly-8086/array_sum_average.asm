; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: arrays on the 8086 - sum and average of N words
; SI walks through the array (ADD SI,2 for words); LOOP uses CX as counter.
; The average is sum / N using DIV (quotient and remainder printed).
; Build: masm array_sum_average.asm; link array_sum_average.obj; array_sum_average
; Output: Sum = 1360, Average = 136 remainder 0

.MODEL SMALL
.STACK 100h
.DATA
arr     DW 120, 45, 300, 87, 211, 64, 150, 99, 33, 251
n       EQU 10                ; number of elements (a constant, not memory)
sum     DW ?
m1      DB 'Sum     = $'
m2      DB 0Dh, 0Ah, 'Average = $'
m3      DB ' remainder $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  SI, arr          ; SI -> first element
        MOV  CX, n            ; loop counter
        XOR  AX, AX           ; AX = running sum
SUMLP:  ADD  AX, [SI]         ; sum += element
        ADD  SI, 2            ; words are 2 bytes apart
        LOOP SUMLP            ; CX--, repeat while CX != 0
        MOV  sum, AX
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        MOV  AX, sum
        CALL PRINT_NUM
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        MOV  AX, sum
        XOR  DX, DX           ; DX:AX = sum
        MOV  BX, n
        DIV  BX               ; AX = average, DX = remainder
        PUSH DX
        CALL PRINT_NUM
        LEA  DX, m3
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
