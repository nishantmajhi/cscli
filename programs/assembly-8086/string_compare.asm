; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: string operations - comparing two strings with REPE CMPSB
; CMPSB compares DS:[SI] with ES:[DI] and advances both; REPE repeats while
; the bytes are equal and CX != 0. Lengths are compared first.
; Build: masm string_compare.asm; link string_compare.obj; string_compare
; Input: two lines of text.

.MODEL SMALL
.STACK 100h
.DATA
p1      DB 'Enter first string : $'
p2      DB 0Dh, 0Ah, 'Enter second string: $'
same    DB 0Dh, 0Ah, 'The strings are equal.$'
diff    DB 0Dh, 0Ah, 'The strings are different.$'
s1      DB 80, ?, 81 DUP(?)
s2      DB 80, ?, 81 DUP(?)
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  ES, AX           ; CMPSB reads its second operand from ES
        LEA  DX, p1
        MOV  AH, 09h
        INT  21h
        LEA  DX, s1
        MOV  AH, 0Ah
        INT  21h
        LEA  DX, p2
        MOV  AH, 09h
        INT  21h
        LEA  DX, s2
        MOV  AH, 0Ah
        INT  21h
        MOV  AL, s1+1
        CMP  AL, s2+1         ; different lengths -> different strings
        JNE  NOTEQ
        MOV  CL, AL
        MOV  CH, 0            ; CX = common length
        JCXZ EQUAL            ; both empty
        LEA  SI, s1+2
        LEA  DI, s2+2
        CLD                   ; compare forward
        REPE CMPSB            ; stops at the first mismatch (ZF = 0)
        JNE  NOTEQ
EQUAL:  LEA  DX, same
        JMP  SHOW
NOTEQ:  LEA  DX, diff
SHOW:   MOV  AH, 09h
        INT  21h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
