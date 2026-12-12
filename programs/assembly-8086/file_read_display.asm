; Course: CSC167 Microprocessor
; Lab 4: DOS INT 21h file I/O - open a file, read it and display it
; 3Dh open (AL = 0 read-only) -> handle; 3Fh read (returns bytes read in AX,
; 0 at end of file); 40h with handle 1 (standard output) prints the buffer.
; Build: masm file_read_display.asm; link file_read_display.obj; run in DOS
; Input: STUDENT.TXT (create it first with file_create_write.asm).

.MODEL SMALL
.STACK 100h
.DATA
fname   DB 'STUDENT.TXT', 0
buffer  DB 128 DUP(?)
handle  DW ?
merr    DB 'Cannot open STUDENT.TXT$'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  AH, 3Dh          ; open existing file
        MOV  AL, 0            ; access mode 0 = read only
        LEA  DX, fname
        INT  21h
        JC   ERROR
        MOV  handle, AX
READLP: MOV  AH, 3Fh          ; read from file
        MOV  BX, handle
        MOV  CX, 128          ; up to 128 bytes at a time
        LEA  DX, buffer
        INT  21h
        JC   CLOSE
        CMP  AX, 0            ; 0 bytes read -> end of file
        JE   CLOSE
        MOV  CX, AX           ; bytes actually read
        MOV  AH, 40h          ; write ...
        MOV  BX, 1            ; ... to handle 1 = the screen
        LEA  DX, buffer
        INT  21h
        JMP  READLP           ; next chunk
CLOSE:  MOV  AH, 3Eh
        MOV  BX, handle
        INT  21h
        JMP  QUIT
ERROR:  LEA  DX, merr
        MOV  AH, 09h
        INT  21h
QUIT:   MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
