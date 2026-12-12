; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: string operations - uppercase, lowercase and toggle case
; ASCII letters differ only in bit 5 (20h): 'a' = 61h, 'A' = 41h.
; AND 0DFh clears it (upper), OR 20h sets it (lower), XOR 20h toggles it.
; Build: masm case_conversion.asm; link case_conversion.obj; case_conversion
; Input: a line of text, e.g. "Hello World 123"

.MODEL SMALL
.STACK 100h
.DATA
prompt  DB 'Enter a string: $'
mu      DB 0Dh, 0Ah, 'Uppercase     : $'
ml      DB 0Dh, 0Ah, 'Lowercase     : $'
mt      DB 0Dh, 0Ah, 'Toggled       : $'
buf     DB 80, ?, 81 DUP(?)
out1    DB 81 DUP('$')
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
        LEA  DX, mu
        MOV  BL, 0            ; mode 0 = uppercase
        CALL CONVERT
        LEA  DX, ml
        MOV  BL, 1            ; mode 1 = lowercase
        CALL CONVERT
        LEA  DX, mt
        MOV  BL, 2            ; mode 2 = toggle
        CALL CONVERT
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; CONVERT: prints the label at DX, then the input converted according to BL.
CONVERT PROC
        MOV  AH, 09h
        INT  21h              ; label
        MOV  CL, buf+1
        MOV  CH, 0
        LEA  SI, buf+2
        LEA  DI, out1
        JCXZ CV_END
CV_LP:  MOV  AL, [SI]
        MOV  AH, AL
        OR   AH, 20h          ; AH = lowercase version, used for the test
        CMP  AH, 'a'
        JB   CV_ST            ; not a letter -> copy unchanged
        CMP  AH, 'z'
        JA   CV_ST
        CMP  BL, 0
        JNE  CV_L
        AND  AL, 0DFh         ; uppercase: clear bit 5
        JMP  CV_ST
CV_L:   CMP  BL, 1
        JNE  CV_T
        OR   AL, 20h          ; lowercase: set bit 5
        JMP  CV_ST
CV_T:   XOR  AL, 20h          ; toggle bit 5
CV_ST:  MOV  [DI], AL
        INC  SI
        INC  DI
        LOOP CV_LP
CV_END: MOV  BYTE PTR [DI], '$'
        LEA  DX, out1
        MOV  AH, 09h
        INT  21h
        RET
CONVERT ENDP
END MAIN
