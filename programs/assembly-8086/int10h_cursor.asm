; Course: CSC167 Microprocessor
; Lab 4: BIOS INT 10h - cursor position and cursor shape
; AH=02h sets the cursor (DH = row, DL = column, BH = page); AH=03h reads it
; back; AH=01h changes the cursor shape (CH = start line, CL = end line).
; Prints a diagonal of stars by moving the cursor, and text at the centre.
; Build: masm int10h_cursor.asm; link int10h_cursor.obj; run it in DOS/emu8086

.MODEL SMALL
.STACK 100h
.DATA
msg     DB 'Centre of the screen$'
bye     DB 'Press any key...$'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  AX, 0003h        ; set 80x25 text mode (clears the screen)
        INT  10h
        MOV  CX, 10           ; 10 stars
        MOV  DH, 2            ; start row
        MOV  DL, 5            ; start column
STARS:  MOV  AH, 02h          ; set cursor position
        MOV  BH, 0            ; video page 0
        INT  10h
        PUSH DX
        MOV  DL, '*'
        MOV  AH, 02h          ; DOS: print character at the cursor
        INT  21h
        POP  DX
        INC  DH               ; next row
        ADD  DL, 3            ; three columns to the right
        LOOP STARS
        MOV  AH, 02h
        MOV  BH, 0
        MOV  DH, 12           ; row 12 of 0-24
        MOV  DL, 30           ; column 30: (80 - 20) / 2
        INT  10h
        LEA  DX, msg
        MOV  AH, 09h
        INT  21h
        MOV  AH, 01h          ; cursor shape: full block
        MOV  CH, 0            ; start scan line
        MOV  CL, 7            ; end scan line
        INT  10h
        MOV  AH, 02h
        MOV  BH, 0
        MOV  DX, 1800h        ; DH = 24 (last row), DL = 0
        INT  10h
        LEA  DX, bye
        MOV  AH, 09h
        INT  21h
        MOV  AH, 00h          ; wait for a key
        INT  16h
        MOV  AH, 01h          ; restore the normal underline cursor
        MOV  CX, 0607h
        INT  10h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
