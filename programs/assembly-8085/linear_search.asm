; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - searching a number in an array
; Compares each element with the key. If found, stores its position (1-based)
; and FFH meaning "found"; otherwise stores 00H, 00H.
; Run: on an 8085 kit/simulator, key at 8050H, N at 8051H, data from 8052H;
;      execute from 8000H; [8060H]=FFH if found, [8061H]=position.
; Sample: key 67H in 45 12 89 03 67 22 -> [8060H]=FFH [8061H]=05H

        ORG  8050H
        DB   67H          ; key to search for
        DB   06H          ; N
        DB   45H, 12H, 89H, 03H, 67H, 22H

        ORG  8000H
        LDA  8050H
        MOV  B,A          ; B = key
        LDA  8051H
        MOV  C,A          ; C = elements left
        MVI  D,00H        ; D = position counter
        LXI  H,8052H      ; HL -> first element
LOOP:   INR  D            ; position of the element at HL
        MOV  A,M
        CMP  B            ; element == key ?
        JZ   FOUND
        INX  H
        DCR  C
        JNZ  LOOP
        XRA  A            ; not found: A = 0
        STA  8060H
        STA  8061H
        HLT
FOUND:  MVI  A,0FFH
        STA  8060H        ; found flag
        MOV  A,D
        STA  8061H        ; position
        HLT
