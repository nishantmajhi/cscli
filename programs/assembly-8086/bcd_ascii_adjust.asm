; Course: CSC167 Microprocessor
; Unit 7: 8086 decimal arithmetic - DAA, DAS, AAA, AAM and AAD
; DAA/DAS correct packed-BCD results; AAA/AAM/AAD work on unpacked digits
; (one digit per byte), which is handy for ASCII numbers.
; Build: masm bcd_ascii_adjust.asm; link bcd_ascii_adjust.obj; bcd_ascii_adjust
; Output: DAA 38+45=83, DAS 83-45=38, AAA 8+7=15, AAM 6x7=42, AAD 63/7=9

.MODEL SMALL
.STACK 100h
.DATA
m1      DB 'DAA : 38 + 45 = $'
m2      DB 0Dh, 0Ah, 'DAS : 83 - 45 = $'
m3      DB 0Dh, 0Ah, 'AAA : 8 + 7   = $'
m4      DB 0Dh, 0Ah, 'AAM : 6 x 7   = $'
m5      DB 0Dh, 0Ah, 'AAD : 63 / 7  = $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
; ---- DAA: packed BCD addition ----
        LEA  DX, m1
        CALL PUTS
        MOV  AL, 38h          ; BCD 38
        ADD  AL, 45h          ; binary 7Dh
        DAA                   ; corrected to 83h (BCD 83)
        CALL PRINT_BCD
; ---- DAS: packed BCD subtraction ----
        LEA  DX, m2
        CALL PUTS
        MOV  AL, 83h
        SUB  AL, 45h          ; binary 3Eh
        DAS                   ; corrected to 38h
        CALL PRINT_BCD
; ---- AAA: unpacked addition ----
        LEA  DX, m3
        CALL PUTS
        MOV  AX, 0008h        ; AH = 0, AL = 8
        ADD  AL, 7            ; AL = 0Fh
        AAA                   ; AH = 1, AL = 5  (unpacked 15)
        CALL PRINT_UNPACKED
; ---- AAM: adjust after multiply ----
        LEA  DX, m4
        CALL PUTS
        MOV  AL, 6
        MOV  BL, 7
        MUL  BL               ; AX = 42 = 002Ah
        AAM                   ; AH = AL / 10 = 4, AL = AL mod 10 = 2
        CALL PRINT_UNPACKED
; ---- AAD: adjust BEFORE divide ----
        LEA  DX, m5
        CALL PUTS
        MOV  AX, 0603h        ; unpacked 63 (AH = 6, AL = 3)
        AAD                   ; AX = 6 x 10 + 3 = 63 in binary
        MOV  BL, 7
        DIV  BL               ; AL = 9, AH = 0
        ADD  AL, '0'
        MOV  DL, AL
        MOV  AH, 02h
        INT  21h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

PUTS PROC                     ; print '$' string at DS:DX (AX preserved)
        PUSH AX
        MOV  AH, 09h
        INT  21h
        POP  AX
        RET
PUTS ENDP

; PRINT_BCD: prints the two digits of the packed BCD byte in AL.
PRINT_BCD PROC
        MOV  BL, AL
        MOV  DL, AL
        MOV  CL, 4
        SHR  DL, CL           ; high digit
        ADD  DL, '0'
        MOV  AH, 02h
        INT  21h
        MOV  DL, BL
        AND  DL, 0Fh          ; low digit
        ADD  DL, '0'
        INT  21h              ; AH still 02h
        RET
PRINT_BCD ENDP

; PRINT_UNPACKED: prints AH and AL as two decimal digits (OR 3030h = ASCII).
PRINT_UNPACKED PROC
        OR   AX, 3030h        ; both bytes to ASCII
        MOV  BX, AX
        MOV  DL, BH
        MOV  AH, 02h
        INT  21h
        MOV  DL, BL
        INT  21h
        RET
PRINT_UNPACKED ENDP
END MAIN
