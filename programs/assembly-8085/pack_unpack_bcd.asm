; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - packing and unpacking BCD digits
; Packing: two unpacked digits (0X, 0Y) -> one byte XY. Unpacking reverses it.
; Uses ANI masks and the rotate instructions RLC/RRC.
; Run: on an 8085 kit/simulator, unpacked digits at 8050H, 8051H and a packed
;      byte at 8052H; execute from 8000H; packed result 8060H, unpacked 8061-62H.
; Sample: 05H,09H -> 59H;  83H -> 08H,03H

        ORG  8050H
        DB   05H, 09H     ; two unpacked digits
        DB   83H          ; a packed byte to unpack

        ORG  8000H
; ---- packing ----
        LDA  8050H        ; A <- first digit (most significant)
        RLC
        RLC
        RLC
        RLC               ; A = 50H
        MOV  B,A
        LDA  8051H        ; A <- 09H
        ORA  B            ; A = 59H
        STA  8060H
; ---- unpacking ----
        LDA  8052H        ; A <- 83H
        MOV  B,A
        ANI  0F0H         ; A = 80H
        RRC
        RRC
        RRC
        RRC               ; A = 08H
        STA  8061H
        MOV  A,B
        ANI  0FH          ; A = 03H
        STA  8062H
        HLT
