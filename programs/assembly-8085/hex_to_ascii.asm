; Course: CSC167 Microprocessor
; Unit 4 / Lab: Base conversion - hex byte to two ASCII characters
; Each nibble 0-9 becomes '0'-'9' (add 30H); A-F becomes 'A'-'F' (add 37H).
; A subroutine converts one nibble, showing CALL/RET.
; Run: on an 8085 kit/simulator, byte at 8050H, execute from 8000H; ASCII
;      code of the high digit at 8060H, low digit at 8061H.
; Sample: 9EH -> [8060H]=39H ('9') [8061H]=45H ('E')

        ORG  8050H
        DB   9EH

        ORG  8000H
        LXI  SP,80FFH     ; initialise the stack before using CALL
        LDA  8050H
        MOV  B,A          ; save the byte
        RRC               ; move the high nibble down
        RRC
        RRC
        RRC
        CALL NIB2ASC      ; convert it
        STA  8060H
        MOV  A,B
        CALL NIB2ASC      ; convert the low nibble
        STA  8061H
        HLT

; NIB2ASC: converts the low nibble of A to its ASCII code, result in A.
NIB2ASC:ANI  0FH          ; keep only 4 bits (0-15)
        CPI  0AH          ; is it 0-9 ?
        JC   DIGIT
        ADI  07H          ; A-F: extra 7 so that 0AH + 37H = 41H = 'A'
DIGIT:  ADI  30H          ; 0-9: 30H = '0'
        RET
