; Course: CSC167 Microprocessor
; Unit 7 / Lab 3: arrays - largest and smallest element (signed comparison)
; CMP followed by JG/JL compares as signed numbers; JA/JB would be unsigned.
; Build: masm largest_smallest.asm; link largest_smallest.obj; largest_smallest
; Output: Largest = 87, Smallest = 3 (array contains small positive bytes)

.MODEL SMALL
.STACK 100h
.DATA
arr     DB 23, 7, 87, 45, 3, 66, 12, 50
n       EQU 8
m1      DB 'Largest  = $'
m2      DB 0Dh, 0Ah, 'Smallest = $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  SI, arr
        MOV  BL, [SI]         ; BL = largest so far
        MOV  BH, [SI]         ; BH = smallest so far
        MOV  CX, n-1          ; remaining elements
NEXT:   INC  SI
        MOV  AL, [SI]
        CMP  AL, BL
        JLE  NOTBIG           ; AL <= largest -> not a new maximum
        MOV  BL, AL
NOTBIG: CMP  AL, BH
        JGE  NOTSML           ; AL >= smallest -> not a new minimum
        MOV  BH, AL
NOTSML: LOOP NEXT
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        MOV  AL, BL
        MOV  AH, 0
        CALL PRINT_NUM
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        MOV  AL, BH
        MOV  AH, 0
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
