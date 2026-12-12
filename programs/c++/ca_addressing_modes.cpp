// Course: CSC213 Computer Architecture
// Unit 5.2: Addressing Modes
// Computes the effective address and the operand loaded into AC for each
// addressing mode, using the numerical example of Mano Fig. 8-7: a two-word
// "LOAD to AC" instruction at 200-201 with address field 500, PC = 200,
// R1 = 400, XR = 100.
// Build: g++ -Wall -std=c++17 ca_addressing_modes.cpp -o ca_addressing_modes && ./ca_addressing_modes
#include <iomanip>
#include <iostream>
#include <map>
#include <string>
using namespace std;

map<int, int> M;          // sparse memory: address -> contents

int mem(int a) { return M.count(a) ? M[a] : 0; }

int main() {
    M[200] = 0;           // opcode + mode (not used here)
    M[201] = 500;         // address field of the instruction
    M[202] = 0;           // next instruction
    M[399] = 450;
    M[400] = 700;
    M[500] = 800;
    M[600] = 900;
    M[702] = 325;
    M[800] = 300;

    int PC = 200, R1 = 400, XR = 100;
    int addressField = M[201];
    int pcAfterFetch = PC + 2;        // two-word instruction: PC = 202 during execution

    struct Row { string mode; int ea; int ac; string rule; };
    Row rows[] = {
        {"Direct address", addressField, mem(addressField), "EA = address field"},
        {"Immediate operand", 201, addressField, "operand is in the instruction itself"},
        {"Indirect address", mem(addressField), mem(mem(addressField)), "EA = M[address field]"},
        {"Relative address", pcAfterFetch + addressField, mem(pcAfterFetch + addressField), "EA = PC + address field"},
        {"Indexed address", XR + addressField, mem(XR + addressField), "EA = XR + address field"},
        {"Register", -1, R1, "operand is R1"},
        {"Register indirect", R1, mem(R1), "EA = R1"},
        {"Autoincrement", R1, mem(R1), "EA = R1, then R1 <- R1 + 1"},
        {"Autodecrement", R1 - 1, mem(R1 - 1), "R1 <- R1 - 1, then EA = R1"},
    };

    cout << "PC = " << PC << ", R1 = " << R1 << ", XR = " << XR
         << ", address field = " << addressField << endl << endl;
    cout << left << setw(20) << "Addressing mode" << setw(10) << "EA" << setw(8) << "AC" << "Rule" << endl;
    for (const Row &r : rows)
        cout << setw(20) << r.mode << setw(10) << (r.ea < 0 ? string("-") : to_string(r.ea))
             << setw(8) << r.ac << r.rule << endl;
    cout << "\n(Implied mode: operand is implicit, e.g. CMA complements AC; no EA.)" << endl;
    return 0;
}
