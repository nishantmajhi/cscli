; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: string operations - palindrome check
; Compares the first and last characters, moving the two pointers toward the
; middle; any mismatch means "not a palindrome".
; Build: masm palindrome.asm; link palindrome.obj; palindrome
; Input: a word, e.g. "madam" (palindrome) or "hello" (not)

.MODEL SMALL
.STACK 100h
.DATA
prompt  DB 'Enter a string: $'
yes     DB 0Dh, 0Ah, 'It is a palindrome.$'
no      DB 0Dh, 0Ah, 'It is not a palindrome.$'
buf     DB 80, ?, 81 DUP(?)
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, prompt
        MOV  AH, 09h
        INT  21h
        LEA  DX, buf
        MOV  AH, 0Ah
        INT  21h
        MOV  CL, buf+1
        MOV  CH, 0            ; CX = length
        LEA  SI, buf+2        ; SI -> first character
        MOV  DI, SI
        ADD  DI, CX
        DEC  DI               ; DI -> last character
        SHR  CX, 1            ; only length/2 comparisons are needed
        JCXZ ISPAL            ; 0 or 1 characters: trivially a palindrome
CHECK:  MOV  AL, [SI]
        CMP  AL, [DI]
        JNE  NOTPAL           ; mismatch
        INC  SI               ; move inward from the left
        DEC  DI               ; move inward from the right
        LOOP CHECK
ISPAL:  LEA  DX, yes
        JMP  PRINT
NOTPAL: LEA  DX, no
PRINT:  MOV  AH, 09h
        INT  21h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
