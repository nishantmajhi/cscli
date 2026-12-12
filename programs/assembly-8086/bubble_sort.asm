; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: arrays - bubble sort of words, ascending and descending
; Nested loops: the outer counter is kept in DX, the inner in CX (for LOOP).
; XCHG swaps a register with memory. Prints the array before and after.
; Build: masm bubble_sort.asm; link bubble_sort.obj; bubble_sort
; Output: Original: 64 25 12 22 11 90 / Ascending: 11 12 22 25 64 90 /
;         Descending: 90 64 25 22 12 11

.MODEL SMALL
.STACK 100h
.DATA
arr     DW 64, 25, 12, 22, 11, 90
n       EQU 6
m0      DB 'Original  : $'
m1      DB 0Dh, 0Ah, 'Ascending : $'
m2      DB 0Dh, 0Ah, 'Descending: $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, m0
        MOV  AH, 09h
        INT  21h
        CALL SHOW
        MOV  BP, 0            ; BP = 0 -> ascending
        CALL SORT
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        CALL SHOW
        MOV  BP, 1            ; BP = 1 -> descending
        CALL SORT
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        CALL SHOW
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; SORT: bubble sort of arr; BP = 0 ascending, BP = 1 descending.
SORT PROC
        MOV  DX, n-1          ; outer loop: n-1 passes
PASS:   MOV  CX, DX           ; inner loop: compare DX pairs
        LEA  SI, arr
INNER:  MOV  AX, [SI]         ; AX = arr[i]
        CMP  BP, 0
        JNE  DESC
        CMP  AX, [SI+2]       ; ascending: swap if arr[i] > arr[i+1]
        JBE  NOSWAP
        JMP  SWAP
DESC:   CMP  AX, [SI+2]       ; descending: swap if arr[i] < arr[i+1]
        JAE  NOSWAP
SWAP:   XCHG AX, [SI+2]       ; arr[i+1] <- arr[i], AX <- old arr[i+1]
        MOV  [SI], AX         ; arr[i] <- old arr[i+1]
NOSWAP: ADD  SI, 2
        LOOP INNER
        DEC  DX
        JNZ  PASS
        RET
SORT ENDP

; SHOW: prints all elements of arr separated by spaces.
SHOW PROC
        LEA  SI, arr
        MOV  CX, n
SH_LP:  MOV  AX, [SI]
        CALL PRINT_NUM
        MOV  DL, ' '
        MOV  AH, 02h
        INT  21h
        ADD  SI, 2
        LOOP SH_LP
        RET
SHOW ENDP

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
