// Course: CSC213 Computer Architecture
// Unit 4: Microprogrammed Control - Control Memory, CAR, Sequencer, Mapping
// Mano's microprogrammed computer: 128-word control memory holding 20-bit
// microinstructions (F1 F2 F3 CD BR AD). Each machine instruction (ADD,
// BRANCH, STORE, EXCHANGE) is mapped to address 0 OPCODE 00 and executed by
// a microroutine; FETCH and INDRCT are shared routines (CALL/RET via SBR).
// Build: g++ -Wall -std=c++17 ca_microprogrammed_control.cpp -o ca_microprogrammed_control && ./ca_microprogrammed_control
#include <cstdint>
#include <iostream>
#include <string>
using namespace std;

// Microoperation fields (subset needed by the routines)
enum F1 { F1_NOP, F1_ADD, F1_CLRAC, F1_INCAC, F1_DRTAC, F1_DRTAR, F1_PCTAR, F1_WRITE };
enum F2 { F2_NOP, F2_SUB, F2_OR, F2_AND, F2_READ, F2_ACTDR, F2_INCDR, F2_PCTDR };
enum F3 { F3_NOP, F3_XOR, F3_COM, F3_SHL, F3_SHR, F3_INCPC, F3_ARTPC };
enum CD { U, I_, S_, Z_ };            // condition: always, indirect bit, AC sign, AC zero
enum BR { JMP, CALL, RET, MAP };

struct MicroInstr {
    int f1, f2, f3, cd, br, ad;
    string label;                      // symbolic text, for the trace
};

MicroInstr CM[128];
uint16_t MEM[2048];
int AC = 0, DR = 0, AR = 0, PC = 0, SBR = 0, CAR = 0;
int IRop = 0, IRi = 0;                 // opcode and I bit of the current instruction

void put(int addr, int f1, int f2, int f3, int cd, int br, int ad, const string &label) {
    CM[addr] = {f1, f2, f3, cd, br, ad, label};
}

void buildControlMemory() {
    const int FETCH = 64, INDRCT = 67;
    // ADD routine at 0 (opcode 0000 -> 0 0000 00)
    put(0, F1_NOP, F2_NOP, F3_NOP, I_, CALL, INDRCT, "ADD:    NOP        I CALL INDRCT");
    put(1, F1_NOP, F2_READ, F3_NOP, U, JMP, 2, "        READ       U JMP NEXT");
    put(2, F1_ADD, F2_NOP, F3_NOP, U, JMP, FETCH, "        ADD        U JMP FETCH");
    // BRANCH at 4 (opcode 0001)
    put(4, F1_NOP, F2_NOP, F3_NOP, S_, JMP, 6, "BRANCH: NOP        S JMP OVER");
    put(5, F1_NOP, F2_NOP, F3_NOP, U, JMP, FETCH, "        NOP        U JMP FETCH");
    put(6, F1_NOP, F2_NOP, F3_NOP, I_, CALL, INDRCT, "OVER:   NOP        I CALL INDRCT");
    put(7, F1_NOP, F2_NOP, F3_ARTPC, U, JMP, FETCH, "        ARTPC      U JMP FETCH");
    // STORE at 8 (opcode 0010)
    put(8, F1_NOP, F2_NOP, F3_NOP, I_, CALL, INDRCT, "STORE:  NOP        I CALL INDRCT");
    put(9, F1_NOP, F2_ACTDR, F3_NOP, U, JMP, 10, "        ACTDR      U JMP NEXT");
    put(10, F1_WRITE, F2_NOP, F3_NOP, U, JMP, FETCH, "        WRITE      U JMP FETCH");
    // EXCHANGE at 12 (opcode 0011)
    put(12, F1_NOP, F2_NOP, F3_NOP, I_, CALL, INDRCT, "EXCHG:  NOP        I CALL INDRCT");
    put(13, F1_NOP, F2_READ, F3_NOP, U, JMP, 14, "        READ       U JMP NEXT");
    put(14, F1_DRTAC, F2_ACTDR, F3_NOP, U, JMP, 15, "        ACTDR,DRTAC U JMP NEXT");
    put(15, F1_WRITE, F2_NOP, F3_NOP, U, JMP, FETCH, "        WRITE      U JMP FETCH");
    // FETCH and INDRCT
    put(64, F1_PCTAR, F2_NOP, F3_NOP, U, JMP, 65, "FETCH:  PCTAR      U JMP NEXT");
    put(65, F1_NOP, F2_READ, F3_INCPC, U, JMP, 66, "        READ,INCPC U JMP NEXT");
    put(66, F1_DRTAR, F2_NOP, F3_NOP, U, MAP, 0, "        DRTAR      U MAP");
    put(67, F1_NOP, F2_READ, F3_NOP, U, JMP, 68, "INDRCT: READ       U JMP NEXT");
    put(68, F1_DRTAR, F2_NOP, F3_NOP, U, RET, 0, "        DRTAR      U RET");
}

// Instruction word: bit 15 = I, bits 14-11 = opcode, bits 10-0 = address
void execute(const MicroInstr &m) {
    // F2 first where it reads registers that F1 overwrites (EXCHANGE: ACTDR, DRTAC)
    int oldAC = AC, oldDR = DR;
    switch (m.f1) {
    case F1_ADD: AC = (AC + DR) & 0xFFFF; break;
    case F1_CLRAC: AC = 0; break;
    case F1_INCAC: AC = (AC + 1) & 0xFFFF; break;
    case F1_DRTAC: AC = oldDR; break;
    case F1_DRTAR: AR = DR & 0x7FF; break;
    case F1_PCTAR: AR = PC; break;
    case F1_WRITE: MEM[AR] = DR; break;
    }
    switch (m.f2) {
    case F2_READ: DR = MEM[AR]; break;
    case F2_ACTDR: DR = oldAC; break;
    case F2_INCDR: DR = (DR + 1) & 0xFFFF; break;
    case F2_PCTDR: DR = PC; break;
    }
    switch (m.f3) {
    case F3_INCPC: PC = (PC + 1) & 0x7FF; break;
    case F3_ARTPC: PC = AR; break;
    }
}

bool condition(int cd) {
    switch (cd) {
    case U: return true;
    case I_: return IRi;
    case S_: return AC & 0x8000;
    case Z_: return AC == 0;
    }
    return false;
}

void sequencer(const MicroInstr &m) {
    bool c = condition(m.cd);
    switch (m.br) {
    case JMP: CAR = c ? m.ad : CAR + 1; break;
    case CALL:
        if (c) { SBR = CAR + 1; CAR = m.ad; } else CAR++;
        break;
    case RET: CAR = SBR; break;
    case MAP:                                    // CAR <- 0 opcode 00
        IRi = (DR >> 15) & 1;
        IRop = (DR >> 11) & 0xF;
        CAR = IRop << 2;
        break;
    }
}

int main() {
    buildControlMemory();
    // Program: ADD 100, ADD I 101 (101 -> 102), STORE 103, EXCHANGE 104, BRANCH 0 (AC +, not taken)
    auto ins = [](int I, int op, int addr) { return (uint16_t)((I << 15) | (op << 11) | addr); };
    MEM[0] = ins(0, 0, 100);
    MEM[1] = ins(1, 0, 101);
    MEM[2] = ins(0, 2, 103);
    MEM[3] = ins(0, 3, 104);
    MEM[4] = ins(0, 1, 0);
    MEM[100] = 25;
    MEM[101] = 102;
    MEM[102] = 17;
    MEM[104] = 99;

    CAR = 64;                                    // start at FETCH
    const char *ops[4] = {"ADD", "BRANCH", "STORE", "EXCHANGE"};
    int fetches = 0;
    for (int step = 0; step < 60; step++) {
        if (CAR == 64) {
            if (fetches == 5) break;             // stop after five instructions
            cout << "---- fetch instruction at PC = " << PC << endl;
            fetches++;
        }
        const MicroInstr &m = CM[CAR];
        cout << "  CAR=" << CAR << (CAR < 10 ? "  " : CAR < 100 ? " " : "") << m.label;
        execute(m);
        sequencer(m);
        if (m.br == MAP) cout << "   -> mapped " << ops[IRop] << (IRi ? " I" : "") << " to CAR=" << CAR;
        cout << "   [AC=" << AC << " DR=" << DR << " AR=" << AR << " PC=" << PC << "]" << endl;
    }
    cout << "\nResult: AC = " << AC << ", M[103] = " << MEM[103] << ", M[104] = " << MEM[104] << endl;
    cout << "Expected: AC = 99 (exchanged), M[103] = 42 (25 + 17), M[104] = 42" << endl;
    return 0;
}
