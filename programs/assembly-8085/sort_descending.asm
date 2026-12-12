; Course: CSC167 Microprocessor
; Unit 4 / Lab 3: Arrays - sorting in descending order (bubble sort)
; Identical to ascending bubble sort except the swap condition is reversed:
; swap when element[i] < element[i+1] (CMP gives CY = 1).
; Run: on an 8085 kit/simulator, N at 8050H, data from 8051H; execute from
;      8000H; the array is sorted in place (examine 8051H onward).
; Sample: 45 12 89 03 67 22 -> 89 67 45 22 12 03

        ORG  8050H
        DB   06H
        DB   45H, 12H, 89H, 03H, 67H, 22H

        ORG  8000H
        LDA  8050H
        MOV  B,A
        DCR  B            ; N-1 passes
        JZ   DONE
PASS:   LXI  H,8051H      ; start of array
        MOV  C,B          ; comparisons in this pass
CMPLP:  MOV  A,M          ; A <- element[i]
        INX  H
        CMP  M            ; element[i] - element[i+1]
        JNC  NOSWAP       ; element[i] >= element[i+1]: correct order
        MOV  D,M          ; swap the pair
        MOV  M,A
        DCX  H
        MOV  M,D
        INX  H
NOSWAP: DCR  C
        JNZ  CMPLP
        DCR  B
        JNZ  PASS
DONE:   HLT
