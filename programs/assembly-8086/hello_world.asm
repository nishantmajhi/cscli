; Course: CSC167 Microprocessor
; Unit 7 / Lab 4: 8086 assembly with an assembler - Hello World (DOS INT 21h)
; Prints a '$'-terminated string with DOS function 09h and exits with 4Ch.
; Build: masm hello_world.asm; link hello_world.obj; then run hello_world
;        (or: tasm hello_world.asm, tlink hello_world.obj; or open in emu8086)

.MODEL SMALL              ; one code segment and one data segment
.STACK 100h               ; 256-byte stack
.DATA
msg     DB 'Hello, World!', 0Dh, 0Ah, '$'   ; CR LF, then '$' ends the string
.CODE
MAIN PROC
        MOV  AX, @DATA    ; DS is not set by DOS: load the data segment ...
        MOV  DS, AX       ; ... via AX (no immediate-to-segment move exists)
        LEA  DX, msg      ; DS:DX -> string
        MOV  AH, 09h      ; DOS function 09h: display string up to '$'
        INT  21h
        MOV  AX, 4C00h    ; DOS function 4Ch: terminate, return code 0
        INT  21h
MAIN ENDP
END MAIN                  ; END <entry point>
