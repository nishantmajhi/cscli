; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: string operations - counting vowels, consonants and words
; Each character is checked against a vowel table using REPNE SCASB.
; Words are counted as transitions from a space to a non-space character.
; Build: masm count_vowels.asm; link count_vowels.obj; count_vowels
; Input: a line of text, e.g. "Tribhuvan University" -> 7 vowels, 12 consonants, 2 words

.MODEL SMALL
.STACK 100h
.DATA
prompt  DB 'Enter a sentence: $'
mv      DB 0Dh, 0Ah, 'Vowels     = $'
mc      DB 0Dh, 0Ah, 'Consonants = $'
mw      DB 0Dh, 0Ah, 'Words      = $'
vowels  DB 'aeiouAEIOU'
buf     DB 80, ?, 81 DUP(?)
nv      DW 0
nc      DW 0
nw      DW 0
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  ES, AX
        LEA  DX, prompt
        MOV  AH, 09h
        INT  21h
        LEA  DX, buf
        MOV  AH, 0Ah
        INT  21h
        MOV  CL, buf+1
        MOV  CH, 0
        JCXZ DONE
        LEA  SI, buf+2
        MOV  BL, ' '          ; BL = previous character (start "after a space")
NEXT:   MOV  AL, [SI]
        CMP  AL, ' '
        JE   ISSPC
        CMP  BL, ' '          ; non-space after a space -> a new word starts
        JNE  CHKV
        INC  nw
CHKV:   PUSH CX
        LEA  DI, vowels
        MOV  CX, 10
        CLD
        REPNE SCASB           ; is AL one of the 10 vowels?
        POP  CX
        JNE  NOTV
        INC  nv
        JMP  ISSPC
NOTV:   MOV  AH, AL
        OR   AH, 20h          ; letter test on the lowercase form
        CMP  AH, 'a'
        JB   ISSPC
        CMP  AH, 'z'
        JA   ISSPC
        INC  nc               ; a letter that is not a vowel
ISSPC:  MOV  BL, AL           ; remember this character
        INC  SI
        LOOP NEXT
DONE:   LEA  DX, mv
        MOV  AH, 09h
        INT  21h
        MOV  AX, nv
        CALL PRINT_NUM
        LEA  DX, mc
        MOV  AH, 09h
        INT  21h
        MOV  AX, nc
        CALL PRINT_NUM
        LEA  DX, mw
        MOV  AH, 09h
        INT  21h
        MOV  AX, nw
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
