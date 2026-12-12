; Course: CSC167 Microprocessor
; Unit 4 / Lab: Base conversion - packed BCD to ASCII (unpacking)
; Splits a packed BCD byte into two unpacked digits and adds 30H to each to
; get printable ASCII characters (as needed to show numbers on a display).
; Run: on an 8085 kit/simulator, BCD byte at 8050H, execute from 8000H;
;      ASCII tens at 8060H, ASCII units at 8061H.
; Sample: 47H -> 34H ('4'), 37H ('7')

        ORG  8050H
        DB   47H

        ORG  8000H
        LDA  8050H        ; A <- packed BCD
        MOV  B,A
        ANI  0F0H         ; tens digit in the upper nibble
        RRC
        RRC
        RRC
        RRC               ; now A = 04H
        ORI  30H          ; same as ADI 30H for 0-9: A = '4'
        STA  8060H
        MOV  A,B
        ANI  0FH          ; units digit
        ORI  30H          ; A = '7'
        STA  8061H
        HLT
