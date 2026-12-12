; Course: CSC167 Microprocessor
; Unit 4: Assembly Language Programming - block transfer in reverse order
; Copies N bytes so that the destination holds them backwards: the source
; pointer moves forward (INX) while the destination pointer moves back (DCX).
; Run: on an 8085 kit/simulator, N at 8050H, data from 8051H; execute from
;      8000H; reversed copy from 8070H.
; Sample: 11 22 33 44 55 -> 55 44 33 22 11 at 8070H

        ORG  8050H
        DB   05H
        DB   11H, 22H, 33H, 44H, 55H

        ORG  8000H
        LXI  H,8050H
        MOV  C,M          ; C <- N
        INX  H            ; HL -> first source byte
        LXI  D,8070H      ; DE = destination start
        MOV  A,E
        ADD  C            ; E + N (no page crossing for this small block)
        MOV  E,A
        DCX  D            ; DE -> last destination byte = 8070H + N - 1
LOOP:   MOV  A,M          ; read from the front of the source
        STAX D            ; write to the back of the destination
        INX  H            ; source moves forward
        DCX  D            ; destination moves backward
        DCR  C
        JNZ  LOOP
        HLT
