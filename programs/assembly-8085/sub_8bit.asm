; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - 8-bit subtraction with borrow
; Computes first - second. If a borrow occurs the result is negative (2's
; complement form); the program also stores the magnitude and a sign flag.
; Run: on an 8085 kit/simulator, numbers at 8050H and 8051H, execute from
;      8000H; [8052H]=difference [8053H]=borrow [8054H]=magnitude.
; Sample: 35H - 4AH -> [8052H]=EBH [8053H]=01H [8054H]=15H

        ORG  8050H
        DB   35H, 4AH     ; minuend, subtrahend

        ORG  8000H
        MVI  C,00H        ; C = borrow flag, assume no borrow
        LDA  8051H        ; A <- subtrahend
        MOV  B,A          ; B <- subtrahend
        LDA  8050H        ; A <- minuend
        SUB  B            ; A <- A - B; CY = 1 means a borrow was needed
        STA  8052H        ; raw difference (2's complement if negative)
        JNC  POSITIVE     ; no borrow -> result already is the magnitude
        INR  C            ; borrow: mark negative
        CMA               ; take the 2's complement of A ...
        INR  A            ; ... to get the magnitude (-x -> x)
POSITIVE:
        STA  8054H        ; magnitude
        MOV  A,C
        STA  8053H        ; borrow/sign flag
        HLT
