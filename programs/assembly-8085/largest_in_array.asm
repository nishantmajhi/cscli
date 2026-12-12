; Course: CSC167 Microprocessor
; Unit 4 / Lab 3: Arrays - largest number in an array
; Scans N unsigned bytes and keeps the biggest seen so far in A.
; Run: on an 8085 kit/simulator, put N at 8050H and the N numbers from 8051H;
;      execute from 8000H; the largest number is stored at 8060H.
; Sample: N=6, 23 7F 05 C4 91 3A -> [8060H]=C4H

        ORG  8050H
        DB   06H                          ; N = number of elements
        DB   23H, 7FH, 05H, 0C4H, 91H, 3AH  ; the array

        ORG  8000H
        LXI  H,8050H      ; HL -> count
        MOV  C,M          ; C <- N
        INX  H            ; HL -> first element
        MOV  A,M          ; assume the first element is the largest
        DCR  C            ; N-1 comparisons remain
        JZ   STORE        ; only one element -> it is the answer
NEXT:   INX  H            ; HL -> next element
        CMP  M            ; A - [HL]: CY = 1 if [HL] is bigger than A
        JNC  SKIP         ; A >= [HL], keep A
        MOV  A,M          ; new largest found
SKIP:   DCR  C
        JNZ  NEXT         ; loop over the remaining elements
STORE:  STA  8060H        ; store the largest
        HLT
