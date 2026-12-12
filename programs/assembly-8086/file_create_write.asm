; Course: CSC167 Microprocessor
; Lab 4: DOS INT 21h file I/O - create a file and write text into it
; 3Ch create (CX = attribute, DS:DX = ASCIIZ name) -> AX = handle,
; 40h write (BX = handle, CX = bytes, DS:DX = buffer), 3Eh close.
; CF = 1 after any of these means an error (code in AX).
; Build: masm file_create_write.asm; link file_create_write.obj; run in DOS
; Output: creates STUDENT.TXT in the current directory (TYPE it to check).

.MODEL SMALL
.STACK 100h
.DATA
fname   DB 'STUDENT.TXT', 0   ; file names are zero-terminated (ASCIIZ)
text    DB 'Name: Sita Sharma', 0Dh, 0Ah
        DB 'Course: CSC167 Microprocessor', 0Dh, 0Ah
tlen    EQU $ - text          ; number of bytes to write
handle  DW ?
mok     DB 'File STUDENT.TXT written successfully.$'
merr    DB 'File error!$'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  AH, 3Ch          ; create (or truncate) a file
        MOV  CX, 0            ; normal attribute
        LEA  DX, fname
        INT  21h
        JC   ERROR            ; CF = 1 -> could not create
        MOV  handle, AX       ; save the file handle
        MOV  AH, 40h          ; write to file
        MOV  BX, handle
        MOV  CX, tlen
        LEA  DX, text
        INT  21h
        JC   ERROR
        MOV  AH, 3Eh          ; close the file (flushes DOS buffers)
        MOV  BX, handle
        INT  21h
        LEA  DX, mok
        JMP  SHOW
ERROR:  LEA  DX, merr
SHOW:   MOV  AH, 09h
        INT  21h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
