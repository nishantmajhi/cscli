; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: string operations - reverse a string
; Copies the input into a second buffer from the last character to the first
; (SI moves backward, DI forward) and prints the result.
; Build: masm string_reverse.asm; link string_reverse.obj; string_reverse
; Input: a line of text, e.g. "microprocessor" -> "rossecorporcim"

.MODEL SMALL
.STACK 100h
.DATA
prompt  DB 'Enter a string: $'
m1      DB 0Dh, 0Ah, 'Reversed      : $'
buf     DB 80, ?, 81 DUP(?)
rev     DB 81 DUP('$')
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
        MOV  CL, buf+1        ; number of characters typed
        MOV  CH, 0
        JCXZ SHOW             ; empty string: nothing to reverse
        LEA  SI, buf+2
        ADD  SI, CX
        DEC  SI               ; SI -> last character
        LEA  DI, rev          ; DI -> start of the result
COPY:   MOV  AL, [SI]
        MOV  [DI], AL
        DEC  SI               ; source goes backward
        INC  DI               ; destination goes forward
        LOOP COPY
        MOV  BYTE PTR [DI], '$' ; terminate for function 09h
SHOW:   LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        LEA  DX, rev
        MOV  AH, 09h
        INT  21h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
