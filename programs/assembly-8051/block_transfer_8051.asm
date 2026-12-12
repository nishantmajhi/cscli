; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Memory accessing - block transfers between memory spaces
; (1) code ROM -> internal RAM with MOVC, (2) internal RAM -> internal RAM
; with @R0/@R1, (3) internal RAM -> external RAM with MOVX @DPTR.
; Assembler: sdas8051. Build: sdas8051 -los block_transfer_8051.asm && sdld -i block_transfer_8051.rel
; Result: RAM 40h-47h and 50h-57h and XRAM 1000h-1007h all hold "MICRO-51".

N       = 8                   ; bytes in the block

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:
; ---- 1. code memory -> internal RAM 40h ----
        mov   dptr,#src       ; DPTR -> source in ROM
        mov   r0,#0x40        ; R0 -> destination in internal RAM
        mov   r2,#N
1$:     clr   a
        movc  a,@a+dptr       ; A <- ROM[DPTR]
        mov   @r0,a           ; RAM[R0] <- A
        inc   dptr
        inc   r0
        djnz  r2,1$
; ---- 2. internal RAM 40h -> internal RAM 50h ----
        mov   r0,#0x40        ; source pointer (only R0 and R1 can be pointers)
        mov   r1,#0x50        ; destination pointer
        mov   r2,#N
2$:     mov   a,@r0
        mov   @r1,a
        inc   r0
        inc   r1
        djnz  r2,2$
; ---- 3. internal RAM 50h -> external RAM 1000h ----
        mov   r0,#0x50
        mov   dptr,#0x1000    ; 16-bit external address
        mov   r2,#N
3$:     mov   a,@r0
        movx  @dptr,a         ; XRAM[DPTR] <- A (only A can go to/from XRAM)
        inc   r0
        inc   dptr
        djnz  r2,3$
        sjmp  .               ; done

src:    .ascii "MICRO-51"     ; 8 bytes of source data in code memory
