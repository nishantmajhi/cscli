; Course: CSC167 Microprocessor
; Unit 7: 8086 string instructions - block transfer with REP MOVSB
; MOVSB copies DS:[SI] -> ES:[DI] and steps SI/DI (+1 if DF = 0, -1 if DF = 1).
; REP repeats it CX times. STOSB fills a block with AL.
; Build: masm block_transfer_movsb.asm; link block_transfer_movsb.obj; run it
; Output: Source / copy / filled block are printed.

.MODEL SMALL
.STACK 100h
.DATA
src     DB 'Block transfer using REP MOVSB$'
len     EQU $ - src           ; length including the '$'
dst     DB len DUP(?)
fill    DB 10 DUP(?), '$'
m1      DB 'Source     : $'
m2      DB 0Dh, 0Ah, 'Destination: $'
m3      DB 0Dh, 0Ah, 'STOSB fill : $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  ES, AX           ; destination segment = data segment
        LEA  SI, src          ; DS:SI -> source
        LEA  DI, dst          ; ES:DI -> destination
        MOV  CX, len          ; number of bytes
        CLD                   ; auto-increment
        REP  MOVSB            ; copy the whole block in one instruction
        LEA  DI, fill
        MOV  AL, '*'
        MOV  CX, 10
        REP  STOSB            ; ES:[DI] <- AL, ten times
        LEA  DX, m1
        CALL PUTS
        LEA  DX, src
        CALL PUTS
        LEA  DX, m2
        CALL PUTS
        LEA  DX, dst
        CALL PUTS
        LEA  DX, m3
        CALL PUTS
        LEA  DX, fill
        CALL PUTS
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

PUTS PROC                     ; print the '$'-terminated string at DS:DX
        MOV  AH, 09h
        INT  21h
        RET
PUTS ENDP
END MAIN
