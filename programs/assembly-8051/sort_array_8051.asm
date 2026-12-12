; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Programming - bubble sort of an array in internal RAM
; The array is first copied from ROM to RAM 40h, then sorted ascending.
; CJNE sets CY when the first operand is smaller, which is used to compare.
; Assembler: sdas8051. Build: sdas8051 -los sort_array_8051.asm && sdld -i sort_array_8051.rel
; Result: RAM 40h-47h = 03 11 12 22 25 45 64 90 (hex)

N       = 8
ARR     = 0x40                ; array start in internal RAM

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   dptr,#data      ; copy the test data into RAM
        mov   r0,#ARR
        mov   r2,#N
cp:     clr   a
        movc  a,@a+dptr
        mov   @r0,a
        inc   dptr
        inc   r0
        djnz  r2,cp

        mov   r3,#N-1         ; outer loop: N-1 passes
pass:   mov   r0,#ARR         ; R0 -> element i
        mov   a,r3
        mov   r2,a            ; inner loop count = remaining passes
inner:  mov   a,@r0           ; A = element[i]
        mov   r1,a            ; keep a copy in R1 (register, not a pointer here)
        inc   r0
        mov   a,@r0           ; A = element[i+1]
        clr   c
        subb  a,r1            ; element[i+1] - element[i]; CY = 1 if smaller
        jnc   noswap          ; already in order
        mov   a,@r0           ; swap: A = element[i+1]
        dec   r0
        mov   @r0,a           ; element[i] = old element[i+1]
        inc   r0
        mov   a,r1
        mov   @r0,a           ; element[i+1] = old element[i]
noswap: djnz  r2,inner
        djnz  r3,pass
        sjmp  .

data:   .db   0x45, 0x12, 0x90, 0x03, 0x64, 0x22, 0x11, 0x25
