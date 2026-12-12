; Course: CSC167 Microprocessor
; Unit 4 / Lab 3: Arrays - sorting in ascending order (bubble sort)
; Makes N-1 passes; in each pass adjacent bytes are compared and swapped if
; the first is larger, so the largest value "bubbles" to the end.
; Run: on an 8085 kit/simulator, N at 8050H, data from 8051H; execute from
;      8000H; the array is sorted in place (examine 8051H onward).
; Sample: 45 12 89 03 67 22 -> 03 12 22 45 67 89

        ORG  8050H
        DB   06H
        DB   45H, 12H, 89H, 03H, 67H, 22H

        ORG  8000H
        LDA  8050H
        MOV  B,A          ; B = outer loop counter (passes)
        DCR  B            ; N-1 passes
        JZ   DONE         ; a single element is already sorted
PASS:   LXI  H,8051H      ; HL -> start of the array for every pass
        MOV  C,B          ; C = comparisons in this pass
CMPLP:  MOV  A,M          ; A <- element[i]
        INX  H            ; HL -> element[i+1]
        CMP  M            ; element[i] - element[i+1]
        JC   NOSWAP       ; element[i] < element[i+1]: already in order
        JZ   NOSWAP       ; equal: no swap needed
        MOV  D,M          ; D <- element[i+1]
        MOV  M,A          ; element[i+1] <- element[i]
        DCX  H            ; back to element[i]
        MOV  M,D          ; element[i] <- old element[i+1]
        INX  H            ; restore HL -> element[i+1]
NOSWAP: DCR  C
        JNZ  CMPLP        ; next pair
        DCR  B
        JNZ  PASS         ; next pass
DONE:   HLT
