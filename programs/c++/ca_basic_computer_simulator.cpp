// Course: CSC213 Computer Architecture
// Unit 3: Basic Computer Organization and Design (Mano's Basic Computer)
// A 4096 x 16 memory, registers AC, DR, AR, PC, IR, TR, E, I, S and the
// instruction cycle (fetch, decode, indirect, execute) for all memory-
// reference instructions (AND ADD LDA STA BUN BSA ISZ), register-reference
// instructions (CLA ... HLT) and the I/O instructions. Runs a sample program.
// Build: g++ -Wall -std=c++17 ca_basic_computer_simulator.cpp -o ca_basic_computer_simulator && ./ca_basic_computer_simulator
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <string>
using namespace std;

uint16_t M[4096];
uint16_t AC = 0, DR = 0, AR = 0, PC = 0, IR = 0, TR = 0;
uint8_t INPR = 0, OUTR = 0;
int E = 0, I = 0, S = 1, FGI = 0, FGO = 1;
string input = "";      // characters waiting at the input device
size_t inPos = 0;

string hex4(uint16_t v) {
    const char *d = "0123456789ABCDEF";
    string s = "0000";
    for (int i = 3; i >= 0; i--) { s[i] = d[v & 0xF]; v >>= 4; }
    return s;
}

void instructionCycle() {
    // T0: AR <- PC ; T1: IR <- M[AR], PC <- PC + 1 ; T2: decode, AR <- IR(0-11), I <- IR(15)
    AR = PC;
    IR = M[AR];
    PC = (PC + 1) & 0xFFF;
    int opcode = (IR >> 12) & 7;
    I = IR >> 15;
    AR = IR & 0xFFF;
    cout << "PC=" << hex4((PC - 1) & 0xFFF) << " IR=" << hex4(IR) << "  ";

    if (opcode != 7) {                       // memory-reference instruction
        if (I) AR = M[AR] & 0xFFF;           // T3: indirect -> AR <- M[AR]
        const char *names[7] = {"AND", "ADD", "LDA", "STA", "BUN", "BSA", "ISZ"};
        cout << names[opcode] << (I ? " I" : "  ") << " " << hex4(AR) << "  ";
        switch (opcode) {
        case 0: DR = M[AR]; AC &= DR; break;
        case 1: {
            DR = M[AR];
            uint32_t sum = (uint32_t)AC + DR;
            AC = sum & 0xFFFF;
            E = (sum >> 16) & 1;
            break;
        }
        case 2: DR = M[AR]; AC = DR; break;
        case 3: M[AR] = AC; break;
        case 4: PC = AR; break;
        case 5: M[AR] = PC; PC = (AR + 1) & 0xFFF; break;     // subroutine call
        case 6: DR = M[AR] + 1; M[AR] = DR; if (DR == 0) PC = (PC + 1) & 0xFFF; break;
        }
    } else if (!I) {                         // register-reference (7xxx)
        uint16_t b = IR & 0xFFF;
        string n;
        if (b & 0x800) { AC = 0; n = "CLA"; }
        if (b & 0x400) { E = 0; n = "CLE"; }
        if (b & 0x200) { AC = ~AC; n = "CMA"; }
        if (b & 0x100) { E = !E; n = "CME"; }
        if (b & 0x080) { int lsb = AC & 1; AC = (AC >> 1) | (E << 15); E = lsb; n = "CIR"; }
        if (b & 0x040) { int msb = AC >> 15; AC = (AC << 1) | E; E = msb; n = "CIL"; }
        if (b & 0x020) { AC++; n = "INC"; }
        if (b & 0x010) { n = "SPA"; if (!(AC & 0x8000)) PC++; }
        if (b & 0x008) { n = "SNA"; if (AC & 0x8000) PC++; }
        if (b & 0x004) { n = "SZA"; if (AC == 0) PC++; }
        if (b & 0x002) { n = "SZE"; if (E == 0) PC++; }
        if (b & 0x001) { n = "HLT"; S = 0; }
        cout << n << "           ";
    } else {                                 // input-output (Fxxx)
        uint16_t b = IR & 0xFFF;
        string n;
        if (b & 0x800) { AC = (AC & 0xFF00) | INPR; FGI = 0; n = "INP"; }
        if (b & 0x400) { OUTR = AC & 0xFF; FGO = 0; n = "OUT"; cout << "[output '" << (char)OUTR << "'] "; FGO = 1; }
        if (b & 0x200) { n = "SKI"; if (FGI) PC++; }
        if (b & 0x100) { n = "SKO"; if (FGO) PC++; }
        cout << n << "           ";
    }
    cout << "AC=" << hex4(AC) << " E=" << E << endl;
}

int main() {
    // Program: add the numbers in a list using indirect addressing and ISZ,
    // then print the letter 'S' (for Sum) through the output device.
    //   100: LDA ZRO      101: STA SUM
    //   102: LDA SUM      103: ADD I PTR    104: STA SUM
    //   105: ISZ PTR      106: ISZ CNT      107: BUN 102
    //   108: LDA CHR      109: OUT          10A: HLT
    uint16_t prog[] = {0x2110, 0x3111, 0x2111, 0x9112, 0x3111, 0x6112, 0x6113, 0x4102,
                       0x2114, 0xF400, 0x7001};
    for (int i = 0; i < 11; i++) M[0x100 + i] = prog[i];
    M[0x110] = 0;          // ZRO
    M[0x111] = 0;          // SUM
    M[0x112] = 0x150;      // PTR -> list
    M[0x113] = 0xFFFC;     // CNT = -4
    M[0x114] = 'S';        // CHR
    uint16_t list[] = {15, 27, 100, 8};
    for (int i = 0; i < 4; i++) M[0x150 + i] = list[i];

    PC = 0x100;
    int steps = 0;
    while (S && steps++ < 100) instructionCycle();
    cout << "\nHalted. SUM (M[111]) = " << M[0x111] << " (expected 150)" << endl;
    return 0;
}
