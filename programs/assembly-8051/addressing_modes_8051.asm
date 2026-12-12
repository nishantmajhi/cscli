; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Addressing modes
; Immediate, register, direct, register indirect (@R0/@R1), indexed
; (MOVC @A+DPTR), external indirect (MOVX @DPTR) and bit addressing.
; Assembler: sdas8051. Build: sdas8051 -los addressing_modes_8051.asm
; Run: step through in a simulator (Keil/EdSim51/Proteus) and watch RAM.

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   a,#0x25         ; immediate: A = 25h ('#' marks a constant)
        mov   r0,a            ; register: R0 = A
        mov   0x40,a          ; direct: internal RAM 40h = 25h (no '#')
        mov   0x41,0x40       ; direct to direct: RAM 41h = RAM 40h
        mov   P1,a            ; SFRs are also reached by direct addressing
        mov   r0,#0x42        ; R0 used as a pointer
        mov   @r0,#0x99       ; register indirect: RAM[R0] = RAM 42h = 99h
        mov   a,@r0           ; A = RAM[42h] = 99h
        mov   dptr,#table     ; DPTR -> table in code memory
        mov   a,#2            ; index 2
        movc  a,@a+dptr       ; indexed: A = table[2] = 30h (code memory read)
        mov   dptr,#0x2000    ; external RAM address
        movx  @dptr,a         ; external indirect: XRAM[2000h] = A
        movx  a,@dptr         ; read it back
        setb  0x00            ; bit addressing: bit 00h = RAM 20h, bit 0
        mov   c,0x00          ; carry flag <- that bit
        mov   P1.7,c          ; port pin P1.7 <- carry
        sjmp  .               ; stop here ('.' = this instruction)

table:  .db   0x10, 0x20, 0x30, 0x40
