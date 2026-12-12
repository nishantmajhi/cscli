; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - block data transfer
; Copies a block of N bytes from a source area to a destination area using
; HL as the source pointer and DE as the destination pointer.
; Run: on an 8085 kit/simulator, N at 8050H, source data from 8051H; execute
;      from 8000H; the copy appears from 8070H.
; Sample: N=5, 11 22 33 44 55 at 8051H -> 11 22 33 44 55 at 8070H

        ORG  8050H
        DB   05H
        DB   11H, 22H, 33H, 44H, 55H

        ORG  8000H
        LXI  H,8050H      ; HL -> count
        MOV  C,M          ; C <- N (loop counter)
        INX  H            ; HL -> first source byte
        LXI  D,8070H      ; DE -> first destination byte
LOOP:   MOV  A,M          ; A <- [HL] (read a source byte)
        STAX D            ; [DE] <- A (write it to the destination)
        INX  H            ; advance both pointers
        INX  D
        DCR  C            ; one byte copied
        JNZ  LOOP         ; repeat until all N bytes are done
        HLT
