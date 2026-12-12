; Course: CSC167 Microprocessor
; Lab 4: BIOS INT 10h graphics - drawing pixels, lines and a rectangle
; Mode 13h is 320x200 with 256 colours. AH=0Ch writes a pixel:
; AL = colour, CX = column (x), DX = row (y), BH = page. AH=0Dh reads one.
; Build: masm int10h_draw_pixel.asm; link int10h_draw_pixel.obj; run in DOS
;        (DOSBox or emu8086). Press a key to return to text mode.

.MODEL SMALL
.STACK 100h
.CODE
MAIN PROC
        MOV  AX, 0013h        ; set graphics mode 13h (320 x 200, 256 colours)
        INT  10h
; ---- one pixel in the middle ----
        MOV  AH, 0Ch          ; write pixel
        MOV  AL, 0Fh          ; white
        MOV  BH, 0
        MOV  CX, 160          ; x
        MOV  DX, 100          ; y
        INT  10h
; ---- horizontal line y = 50, x = 40..279, red ----
        MOV  CX, 40
HLINE:  MOV  AH, 0Ch
        MOV  AL, 04h          ; red
        MOV  DX, 50
        INT  10h
        INC  CX
        CMP  CX, 280
        JB   HLINE
; ---- vertical line x = 60, y = 20..179, green ----
        MOV  DX, 20
VLINE:  MOV  AH, 0Ch
        MOV  AL, 02h          ; green
        MOV  CX, 60
        INT  10h
        INC  DX
        CMP  DX, 180
        JB   VLINE
; ---- diagonal line x = y, yellow ----
        MOV  CX, 0
DIAG:   MOV  DX, CX           ; y = x
        MOV  AH, 0Ch
        MOV  AL, 0Eh          ; yellow
        INT  10h
        INC  CX
        CMP  CX, 200
        JB   DIAG
; ---- filled rectangle (200,120)-(279,179), cycling colours by row ----
        MOV  DX, 120          ; y
RROW:   MOV  CX, 200          ; x
RCOL:   MOV  AH, 0Ch
        MOV  AL, DL           ; colour = row number (low byte) -> stripes
        INT  10h
        INC  CX
        CMP  CX, 280
        JB   RCOL
        INC  DX
        CMP  DX, 180
        JB   RROW
        MOV  AH, 00h          ; wait for a key
        INT  16h
        MOV  AX, 0003h        ; back to 80x25 text mode
        INT  10h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
