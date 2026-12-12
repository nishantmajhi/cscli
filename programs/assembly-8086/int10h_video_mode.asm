; Course: CSC167 Microprocessor
; Lab 4: BIOS INT 10h - get and set the video mode, clear the screen
; AH=0Fh returns the current mode in AL; AH=00h sets a mode (03h = 80x25
; colour text) which also clears the screen. The old mode is restored at exit.
; Build: masm int10h_video_mode.asm; link int10h_video_mode.obj; run it in DOS
;        (DOSBox or emu8086). Press a key to switch modes.

.MODEL SMALL
.STACK 100h
.DATA
m1      DB 'Current video mode (hex): $'
m2      DB 0Dh, 0Ah, 'Press a key for 40x25 text mode (01h)...$'
m3      DB 'This is 40-column mode. Press a key to restore.$'
oldmode DB ?
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  AH, 0Fh          ; BIOS: get video mode
        INT  10h              ; AL = mode, AH = columns, BH = active page
        MOV  oldmode, AL
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        MOV  AL, oldmode
        CALL PRINT_HEX8
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        MOV  AH, 00h          ; wait for a key (BIOS keyboard, INT 16h)
        INT  16h
        MOV  AH, 00h          ; BIOS: set video mode
        MOV  AL, 01h          ; 40x25 16-colour text (screen is cleared)
        INT  10h
        LEA  DX, m3
        MOV  AH, 09h
        INT  21h
        MOV  AH, 00h
        INT  16h
        MOV  AH, 00h
        MOV  AL, oldmode      ; restore the original mode
        INT  10h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; PRINT_HEX8: prints AL as two hex digits.
PRINT_HEX8 PROC
        MOV  BL, AL
        MOV  CL, 4
        SHR  AL, CL           ; high nibble
        CALL PUTNIB
        MOV  AL, BL
        AND  AL, 0Fh          ; low nibble
        CALL PUTNIB
        RET
PRINT_HEX8 ENDP

PUTNIB PROC                   ; print nibble in AL as a hex digit
        ADD  AL, '0'
        CMP  AL, '9'
        JBE  PN_OK
        ADD  AL, 7
PN_OK:  MOV  DL, AL
        MOV  AH, 02h
        INT  21h
        RET
PUTNIB ENDP
END MAIN
