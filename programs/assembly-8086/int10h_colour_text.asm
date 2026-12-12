; Course: CSC167 Microprocessor
; Lab 4: BIOS INT 10h - coloured text with AH=09h and AH=13h, scrolling a window
; Attribute byte = (background << 4) | foreground, e.g. 1Eh = yellow on blue.
; AH=06h scrolls up a rectangle (AL = 0 clears it) and fills it with colour.
; Build: masm int10h_colour_text.asm; link int10h_colour_text.obj; run in DOS

.MODEL SMALL
.STACK 100h
.DATA
title1  DB 'Coloured text using BIOS INT 10h'
tlen    EQU $ - title1
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  ES, AX           ; AH=13h takes the string from ES:BP
        MOV  AX, 0003h        ; 80x25 colour text mode
        INT  10h
; ---- fill a window (rows 5-15, columns 10-69) with white on blue ----
        MOV  AH, 06h          ; scroll window up
        MOV  AL, 0            ; 0 lines = clear the whole window
        MOV  BH, 1Fh          ; attribute: white (F) on blue (1)
        MOV  CH, 5            ; top row
        MOV  CL, 10           ; left column
        MOV  DH, 15           ; bottom row
        MOV  DL, 69           ; right column
        INT  10h
; ---- write a string with an attribute (AH=13h) ----
        MOV  AH, 13h          ; write string
        MOV  AL, 01h          ; mode 1: one attribute in BL, move the cursor
        MOV  BH, 0            ; page
        MOV  BL, 1Eh          ; yellow on blue
        MOV  CX, tlen         ; string length
        MOV  DH, 7            ; row
        MOV  DL, 24           ; column
        LEA  BP, title1       ; ES:BP -> string
        INT  10h
; ---- print the 16 foreground colours with AH=09h ----
        MOV  DH, 10           ; row for the colour bar
        MOV  DL, 16           ; starting column
        MOV  BL, 10h          ; attribute: colour 0 on blue
COLOR:  MOV  AH, 02h          ; position the cursor
        MOV  BH, 0
        INT  10h
        MOV  AH, 09h          ; write char + attribute at the cursor
        MOV  AL, 0DBh         ; solid block character
        MOV  BH, 0
        MOV  CX, 3            ; repeat count: 3 blocks wide
        INT  10h
        ADD  DL, 3            ; next position
        INC  BL               ; next foreground colour
        CMP  BL, 20h
        JB   COLOR
        MOV  AH, 02h
        MOV  BH, 0
        MOV  DX, 1700h        ; cursor to row 23
        INT  10h
        MOV  AH, 00h          ; wait for a key
        INT  16h
        MOV  AX, 0003h        ; reset the screen
        INT  10h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
