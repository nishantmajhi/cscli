// Course: CSC213 Computer Architecture
// Unit 2.3: Logic Microoperations and their Applications
// Prints all 16 logic functions of two variables applied bitwise to
// registers A and B, then shows the applications: selective-set,
// selective-complement, selective-clear, mask, insert and clear.
// Build: g++ -Wall -std=c++17 ca_logic_microoperations.cpp -o ca_logic_microoperations && ./ca_logic_microoperations
#include <bitset>
#include <iostream>
using namespace std;

using Reg = bitset<8>;

int main() {
    Reg A("10101100"), B("11110000");
    cout << "A = " << A << ", B = " << B << endl << endl;

    // Function Fi: bit i of the 4-bit truth table (xy = 00,01,10,11) gives the output
    const char *names[16] = {"F <- 0 (clear)", "F <- A AND B", "F <- A AND B'", "F <- A (transfer)",
                             "F <- A' AND B", "F <- B (transfer)", "F <- A XOR B", "F <- A OR B",
                             "F <- (A OR B)' (NOR)", "F <- (A XOR B)' (XNOR)", "F <- B'", "F <- A OR B'",
                             "F <- A'", "F <- A' OR B", "F <- (A AND B)' (NAND)", "F <- all 1s (set)"};
    for (int f = 0; f < 16; f++) {
        Reg F;
        for (int i = 0; i < 8; i++) {
            int idx = A[i] * 2 + B[i];          // xy = A B
            int table[4] = {(f >> 3) & 1, (f >> 2) & 1, (f >> 1) & 1, f & 1};   // outputs for 00,01,10,11
            F[i] = table[idx];
        }
        cout << "F" << (f < 10 ? " " : "") << f << ": " << F << "  " << names[f] << endl;
    }

    cout << "\nApplications (B is the mask/pattern register):" << endl;
    cout << "Selective-set        A <- A OR B         : " << (A | B) << endl;
    cout << "Selective-complement A <- A XOR B        : " << (A ^ B) << endl;
    cout << "Selective-clear      A <- A AND B'       : " << (A & ~B) << endl;
    cout << "Mask (keep low half) A <- A AND 00001111 : " << (A & Reg("00001111")) << endl;
    Reg newBits("10010000");
    Reg inserted = (A & Reg("00001111")) | newBits;   // mask then OR
    cout << "Insert 1001 in high  (mask, then OR)     : " << inserted << endl;
    cout << "Clear (compare) A <- A XOR A             : " << (A ^ A) << endl;
    return 0;
}
