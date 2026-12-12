// Course: CSC213 Computer Architecture
// Unit 2: One Stage of an Arithmetic Logic Shift Unit (ALU)
// Simulates Mano's ALSU (Table 4-8): S3 S2 select arithmetic (00), logic (01),
// shift right (10) or shift left (11); S1 S0 and Cin select the exact
// operation within the arithmetic and logic groups.
// Build: g++ -Wall -std=c++17 ca_arithmetic_logic_shift_unit.cpp -o ca_arithmetic_logic_shift_unit && ./ca_arithmetic_logic_shift_unit
#include <bitset>
#include <iostream>
using namespace std;

using Reg = bitset<8>;

Reg alsu(Reg A, Reg B, int S3, int S2, int S1, int S0, int Cin, const char *&name) {
    unsigned a = A.to_ulong(), b = B.to_ulong();
    int sel = S1 * 2 + S0;
    if (S3 == 0 && S2 == 0) {                         // arithmetic unit
        unsigned y = (sel == 0) ? b : (sel == 1) ? (~b & 0xFF) : (sel == 2) ? 0 : 0xFF;
        const char *n[8] = {"A + B", "A + B + 1", "A + B'", "A + B' + 1 (A - B)",
                            "A (transfer)", "A + 1", "A - 1", "A (transfer)"};
        name = n[sel * 2 + Cin];
        return Reg((a + y + Cin) & 0xFF);
    }
    if (S3 == 0 && S2 == 1) {                         // logic unit
        const char *n[4] = {"A AND B", "A OR B", "A XOR B", "NOT A"};
        name = n[sel];
        switch (sel) {
        case 0: return A & B;
        case 1: return A | B;
        case 2: return A ^ B;
        default: return ~A;
        }
    }
    if (S3 == 1 && S2 == 0) { name = "shr A"; return A >> 1; }
    name = "shl A";
    return A << 1;
}

int main() {
    Reg A("01101001"), B("00110011");
    cout << "A = " << A << " (" << A.to_ulong() << "), B = " << B << " (" << B.to_ulong() << ")" << endl;
    cout << "S3 S2 S1 S0 Cin  F         Operation" << endl;
    const char *name;
    for (int code = 0; code < 8; code++) {        // arithmetic: S1 S0 Cin
        Reg F = alsu(A, B, 0, 0, code >> 2, (code >> 1) & 1, code & 1, name);
        cout << " 0  0  " << (code >> 2) << "  " << ((code >> 1) & 1) << "  " << (code & 1)
             << "   " << F << "  " << name << endl;
    }
    for (int sel = 0; sel < 4; sel++) {
        Reg F = alsu(A, B, 0, 1, sel >> 1, sel & 1, 0, name);
        cout << " 0  1  " << (sel >> 1) << "  " << (sel & 1) << "  x   " << F << "  " << name << endl;
    }
    Reg F = alsu(A, B, 1, 0, 0, 0, 0, name);
    cout << " 1  0  x  x  x   " << F << "  " << name << endl;
    F = alsu(A, B, 1, 1, 0, 0, 0, name);
    cout << " 1  1  x  x  x   " << F << "  " << name << endl;
    return 0;
}
