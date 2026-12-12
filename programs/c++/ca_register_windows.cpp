// Course: CSC213 Computer Architecture
// Unit 5.3: RISC - Overlapped Register Windows
// Simulates the Berkeley RISC scheme with G global registers and W windows
// of L local registers and C registers shared with each neighbour. A call
// moves the current window pointer (CWP); parameters written by the caller
// in its "out" registers appear in the callee's "in" registers.
// Window size = L + 2C + G, register file size = (L + C) * W + G.
// Build: g++ -Wall -std=c++17 ca_register_windows.cpp -o ca_register_windows && ./ca_register_windows
#include <iostream>
#include <vector>
using namespace std;

const int G = 10, L = 10, C = 6, W = 4;
vector<int> regfile((L + C) * W + G, 0);
int CWP = 0;

// Map a logical register r (0-31) of the current window to a physical index.
// r 0-9 global, 10-15 "in" (shared with caller), 16-25 local, 26-31 "out" (shared with callee)
int physical(int r) {
    int ring = (L + C) * W;
    if (r < G) return ring + r;                                  // globals live after the ring
    int base = CWP * (L + C);
    if (r < G + C) return (base + (r - G)) % ring;               // in
    if (r < G + C + L) return (base + C + (r - G - C)) % ring;   // local
    return (base + C + L + (r - G - C - L)) % ring;              // out = next window's in
}

void call() { CWP = (CWP + 1) % W; cout << "  CALL -> CWP = " << CWP << endl; }
void ret() { CWP = (CWP + W - 1) % W; cout << "  RET  -> CWP = " << CWP << endl; }

int main() {
    cout << "G = " << G << ", L = " << L << ", C = " << C << ", W = " << W << endl;
    cout << "Window size        = L + 2C + G = " << L + 2 * C + G << " registers" << endl;
    cout << "Register file size = (L + C)W + G = " << regfile.size() << " registers\n" << endl;

    regfile[physical(26)] = 7;             // caller puts arguments in out registers R26, R27
    regfile[physical(27)] = 5;
    regfile[physical(0)] = 100;            // a global
    cout << "Caller (window 0) writes R26 = 7, R27 = 5, global R0 = 100" << endl;
    call();
    cout << "  Callee reads R10 = " << regfile[physical(10)] << ", R11 = " << regfile[physical(11)]
         << " (same physical registers " << physical(10) << ", " << physical(11) << ")" << endl;
    regfile[physical(10)] = regfile[physical(10)] * regfile[physical(11)];   // return value in R10
    cout << "  Callee computes R10 = R10 * R11 = " << regfile[physical(10)]
         << ", sees global R0 = " << regfile[physical(0)] << endl;
    ret();
    cout << "Caller reads result in R26 = " << regfile[physical(26)] << endl;
    return 0;
}
