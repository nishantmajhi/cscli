; Course: CSC167 Microprocessor
; Unit 4/7: macro assemblers - defining and using macros with parameters
; A macro is expanded in place by the assembler (no CALL/RET at run time),
; whereas a procedure exists once and is called. LOCAL makes labels unique
; in each expansion.
; Build: masm macros_demo.asm; link macros_demo.obj; macros_demo

PRINT_STR MACRO strname       ; print a '$'-terminated string
        LEA  DX, strname
        MOV  AH, 09h
        INT  21h
ENDM

PRINT_CHAR MACRO char1        ; print one character
        MOV  DL, char1
        MOV  AH, 02h
        INT  21h
ENDM

NEWLINE MACRO                 ; macro without parameters
        PRINT_CHAR 0Dh        ; macros may use other macros
        PRINT_CHAR 0Ah
ENDM

PRINT_DIGITS MACRO startch, howmany ; prints howmany characters from startch
        LOCAL again               ; a fresh label for each expansion
        MOV  CX, howmany
        MOV  BL, startch
again:  PRINT_CHAR BL
        INC  BL
        LOOP again
ENDM

EXIT_DOS MACRO retcode
        MOV  AH, 4Ch
        MOV  AL, retcode
        INT  21h
ENDM

.MODEL SMALL
.STACK 100h
.DATA
m1      DB 'Macros make assembly code shorter and clearer.$'
m2      DB 'Digits : $'
m3      DB 'Letters: $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        PRINT_STR m1          ; expands to LEA / MOV / INT
        NEWLINE
        PRINT_STR m2
        PRINT_DIGITS '0', 10  ; 0123456789
        NEWLINE
        PRINT_STR m3
        PRINT_DIGITS 'A', 26  ; A..Z (second expansion: label renamed)
        NEWLINE
        EXIT_DOS 0
MAIN ENDP
END MAIN
