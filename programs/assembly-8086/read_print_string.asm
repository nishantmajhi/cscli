; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: DOS INT 21h - buffered string input (0Ah) and output (09h)
; Function 0Ah fills a buffer: byte 0 = max length, byte 1 = count actually
; read, then the characters (ending with CR). We put '$' after them and print.
; Build: masm read_print_string.asm; link read_print_string.obj; read_print_string
; Input: type a line (up to 50 characters) and press Enter.

.MODEL SMALL
.STACK 100h
.DATA
prompt  DB 'Enter a string: $'
outmsg  DB 0Dh, 0Ah, 'You entered   : $'
buf     DB 50             ; maximum characters to accept
len     DB ?              ; DOS stores the number of characters read here
text    DB 51 DUP('$')    ; the characters (+1 for the CR)
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, prompt
        MOV  AH, 09h
        INT  21h
        LEA  DX, buf      ; DS:DX -> input buffer
        MOV  AH, 0Ah      ; buffered keyboard input
        INT  21h
        MOV  BL, len      ; number of characters typed
        MOV  BH, 0        ; BX = length as a 16-bit index
        MOV  text[BX], '$' ; overwrite the CR with the string terminator
        LEA  DX, outmsg
        MOV  AH, 09h
        INT  21h
        LEA  DX, text
        MOV  AH, 09h      ; print what was typed
        INT  21h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
