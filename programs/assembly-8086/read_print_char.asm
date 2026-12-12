; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: DOS INT 21h - read a character and print it
; Function 01h reads a key with echo (AL = ASCII); 02h prints the char in DL.
; Shows the character typed and the next character in the ASCII table.
; Build: masm read_print_char.asm; link read_print_char.obj; read_print_char
; Input: press any key.

.MODEL SMALL
.STACK 100h
.DATA
prompt  DB 'Press a key: $'
youtyp  DB 0Dh, 0Ah, 'You typed : $'
nextch  DB 0Dh, 0Ah, 'Next char : $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, prompt
        MOV  AH, 09h
        INT  21h          ; show the prompt
        MOV  AH, 01h      ; read one key (echoed), result in AL
        INT  21h
        MOV  BL, AL       ; keep it: the next INT 21h call changes AL
        LEA  DX, youtyp
        MOV  AH, 09h
        INT  21h
        MOV  DL, BL       ; DL = character to print
        MOV  AH, 02h      ; function 02h: display character
        INT  21h
        LEA  DX, nextch
        MOV  AH, 09h
        INT  21h
        MOV  DL, BL
        INC  DL           ; next ASCII code
        MOV  AH, 02h
        INT  21h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
