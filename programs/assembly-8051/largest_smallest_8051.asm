; Course: CSC335 Microprocessor Based Design
; Unit 4: 8051 Programming - largest and smallest number in a ROM table
; Uses CJNE A,direct,... only to set the carry: after CJNE, CY = 1 means
; A < operand. Results go to RAM 30h (largest), 31h (smallest) and to P1/P2.
; Assembler: sdas8051. Build: sdas8051 -los largest_smallest_8051.asm && sdld -i largest_smallest_8051.rel
; Result: largest = C4h on P1, smallest = 05h on P2

N       = 6
BIG     = 0x30
SMALL   = 0x31

        .area CSEG (ABS,CODE)
        .org  0x0000
        ljmp  main
        .org  0x0030
main:   mov   dptr,#nums
        clr   a
        movc  a,@a+dptr       ; first element
        mov   BIG,a           ; is both the largest ...
        mov   SMALL,a         ; ... and the smallest so far
        mov   r2,#N-1
        mov   r3,#1           ; index of the next element
next:   mov   a,r3
        movc  a,@a+dptr       ; A = nums[index]
        cjne  a,BIG,1$        ; compare with the largest (sets CY)
1$:     jc    2$              ; A < BIG -> not a new largest
        mov   BIG,a
2$:     cjne  a,SMALL,3$      ; compare with the smallest
3$:     jnc   4$              ; A >= SMALL -> not a new smallest
        mov   SMALL,a
4$:     inc   r3
        djnz  r2,next
        mov   P1,BIG          ; show the results on the ports
        mov   P2,SMALL
        sjmp  .

nums:   .db   0x23, 0x7F, 0x05, 0xC4, 0x91, 0x3A
