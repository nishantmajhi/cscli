; Course: CSC167 Microprocessor
; Unit 4/7: procedures - passing parameters in registers and on the stack
; ADD_REG gets its inputs in AX/BX. ADD_STK gets them on the stack and reads
; them through BP ([BP+4], [BP+6]); RET 4 removes the two parameters.
; Build: masm procedures_stack_params.asm; link procedures_stack_params.obj; run it
; Output: Register method: 1500 / Stack method: 4000

.MODEL SMALL
.STACK 100h
.DATA
m1      DB 'Register method: $'
m2      DB 0Dh, 0Ah, 'Stack method   : $'
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        LEA  DX, m1
        MOV  AH, 09h
        INT  21h
        MOV  AX, 1000
        MOV  BX, 500
        CALL ADD_REG          ; result in AX
        CALL PRINT_NUM
        LEA  DX, m2
        MOV  AH, 09h
        INT  21h
        MOV  AX, 2500
        PUSH AX               ; first parameter
        MOV  AX, 1500
        PUSH AX               ; second parameter
        CALL ADD_STK          ; result in AX, parameters removed by RET 4
        CALL PRINT_NUM
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP

; ADD_REG: AX = AX + BX (parameters in registers)
ADD_REG PROC NEAR
        ADD  AX, BX
        RET
ADD_REG ENDP

; ADD_STK: AX = param1 + param2 (parameters on the stack)
; Stack after PUSH BP:  [BP] = old BP, [BP+2] = return address,
;                       [BP+4] = second param, [BP+6] = first param
ADD_STK PROC NEAR
        PUSH BP
        MOV  BP, SP           ; BP gives a fixed view of the stack frame
        MOV  AX, [BP+6]       ; first parameter (2500); BP addressing uses SS
        ADD  AX, [BP+4]       ; + second parameter (1500)
        POP  BP
        RET  4                ; return and discard 4 bytes of parameters
ADD_STK ENDP

; PRINT_NUM: prints AX as an unsigned decimal number (repeated division by 10).
PRINT_NUM PROC
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        MOV  BX, 10
        XOR  CX, CX           ; digit counter
PN_DIV: XOR  DX, DX
        DIV  BX               ; AX = AX / 10, DX = digit
        PUSH DX
        INC  CX
        OR   AX, AX
        JNZ  PN_DIV
PN_OUT: POP  DX               ; print digits most significant first
        ADD  DL, '0'
        MOV  AH, 02h
        INT  21h
        LOOP PN_OUT
        POP  DX
        POP  CX
        POP  BX
        POP  AX
        RET
PRINT_NUM ENDP
END MAIN
