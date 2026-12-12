; Course: CSC167 Microprocessor
; Lab 4: BIOS INT 12h - conventional memory size; INT 11h - equipment list
; INT 12h returns in AX the amount of base memory in KB (normally 640).
; INT 11h returns the equipment word (bit 1 = maths coprocessor, bits 6-7 =
; number of floppy drives - 1, bits 4-5 = initial video mode).
; Build: masm int12h_memory_size.asm; link int12h_memory_size.obj; run in DOS
; Output: Base memory = 640 KB (value depends on the machine/emulator)

.MODEL SMALL
.STACK 100h
.DATA
m1      DB 'Base (conventional) memory = $'
m2      DB ' KB', 0Dh, 0Ah, 'Equipment word (binary)    = $'
m3      DB 0Dh, 0Ah, 'Maths coprocessor present  : $'
myes    DB 'yes$'
mno     DB 'no$'
equip   DW ?
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        INT  12h              ; BIOS memory size: AX = KB of base memory
        PUSH AX
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        POP  AX
        CALL PRINT_NUM
        INT  11h              ; BIOS equipment list: AX = equipment word
        MOV  equip, AX
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        MOV  BX, equip
        MOV  CX, 16
BITS:   SHL  BX, 1            ; print the 16 bits, MSB first
        MOV  DL, '0'
        ADC  DL, 0
        MOV  AH, 02h
        INT  21h
        LOOP BITS
        LEA  DX, m3
        MOV  AH, 09h
        INT  21h
        LEA  DX, mno
        TEST equip, 0002h     ; bit 1 set -> coprocessor installed
        JZ   SHOWCP
        LEA  DX, myes
SHOWCP: MOV  AH, 09h
        INT  21h
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; PRINT_NUM: prints AX as an unsigned decimal number (repeated division by 10).
PRINT_NUM PROC
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        MOV  BX, 10
        XOR  CX, CX           ; digit counter
PN_DIV: XOR  DX, DX
        DIV  BX               ; AX = AX / 10, DX = digit
        PUSH DX
        INC  CX
        OR   AX, AX
        JNZ  PN_DIV
PN_OUT: POP  DX               ; print digits most significant first
        ADD  DL, '0'
        MOV  AH, 02h
        INT  21h
        LOOP PN_OUT
        POP  DX
        POP  CX
        POP  BX
        POP  AX
        RET
PRINT_NUM ENDP
END MAIN
