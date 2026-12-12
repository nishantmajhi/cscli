; Course: CSC167 Microprocessor
; Unit 7: 8086 addressing modes
; Immediate, register, direct, register indirect, based, indexed and
; based-indexed (with displacement) addressing, each loading from an array.
; Effective address (EA) is added to DS x 16 to form the physical address.
; Build: masm addressing_modes.asm; link addressing_modes.obj; run it in a
;        debugger (DEBUG, Turbo Debugger or emu8086) and watch the registers.

.MODEL SMALL
.STACK 100h
.DATA
arr     DW 1111h, 2222h, 3333h, 4444h, 5555h
var     DW 0ABCDh
.CODE
MAIN PROC
        MOV  AX, @DATA
        MOV  DS, AX
        MOV  AX, 1234h        ; immediate     : AX = 1234h
        MOV  BX, AX           ; register      : BX = AX
        MOV  CX, var          ; direct        : CX = [var] = ABCDh
        LEA  SI, arr          ; SI = offset of arr
        MOV  AX, [SI]         ; reg. indirect : AX = arr[0] = 1111h
        MOV  BX, OFFSET arr
        MOV  AX, [BX+4]       ; based         : EA = BX + 4 -> arr[2] = 3333h
        MOV  DI, 6
        MOV  AX, arr[DI]      ; indexed       : EA = arr + DI -> arr[3] = 4444h
        MOV  SI, 2
        MOV  AX, [BX+SI]      ; based indexed : EA = BX + SI -> arr[1] = 2222h
        MOV  AX, [BX+SI+6]    ; based indexed + displacement -> arr[4] = 5555h
        MOV  DX, 3F8h         ; (I/O addressing would use IN/OUT with DX)
        MOV  AX, 4C00h
        INT  21h
MAIN ENDP
END MAIN
