// Course: CSC213 Computer Architecture
// Unit 2.4: Shift Microoperations - Logical, Circular and Arithmetic Shifts,
//           Hardware Implementation of a Shifter
// Implements shl, shr, cil, cir, ashl (with overflow detection) and ashr on
// an 8-bit register, then simulates the 4-bit combinational shifter built
// from 2x1 multiplexers (select S = 0 shift right, S = 1 shift left).
// Build: g++ -Wall -std=c++17 ca_shift_microoperations.cpp -o ca_shift_microoperations && ./ca_shift_microoperations
#include <bitset>
#include <iostream>
using namespace std;

const int N = 8;
using Reg = bitset<N>;

Reg shl(Reg r) { return r << 1; }                         // 0 enters at the right
Reg shr(Reg r) { return r >> 1; }                         // 0 enters at the left
Reg cil(Reg r) { return (r << 1) | (r >> (N - 1)); }      // MSB wraps to LSB
Reg cir(Reg r) { return (r >> 1) | (r << (N - 1)); }      // LSB wraps to MSB
Reg ashr(Reg r) {                                          // sign bit is copied
    Reg s = r >> 1;
    s[N - 1] = r[N - 1];
    return s;
}
Reg ashl(Reg r, bool &overflow) {                          // multiply by 2
    overflow = r[N - 1] != r[N - 2];                       // Vs = R(n-1) xor R(n-2)
    return r << 1;
}

int signedValue(Reg r) { return r[N - 1] ? (int)r.to_ulong() - (1 << N) : (int)r.to_ulong(); }

// Mano Fig 4-12: each output Hi is a 2x1 mux; S=0 picks A(i+1) (right), S=1 picks A(i-1) (left)
bitset<4> shifter4(bitset<4> A, int S, int IR, int IL) {
    bitset<4> H;
    for (int i = 0; i < 4; i++) {
        int right = (i == 3) ? IR : A[i + 1];
        int left = (i == 0) ? IL : A[i - 1];
        H[i] = S ? left : right;
    }
    return H;
}

int main() {
    Reg R("10110101");
    bool v;
    cout << "R            = " << R << "  (signed " << signedValue(R) << ")" << endl;
    cout << "shl R        = " << shl(R) << endl;
    cout << "shr R        = " << shr(R) << endl;
    cout << "cil R        = " << cil(R) << endl;
    cout << "cir R        = " << cir(R) << endl;
    cout << "ashr R       = " << ashr(R) << "  (signed " << signedValue(ashr(R)) << ", i.e. divided by 2)" << endl;
    Reg r2 = ashl(R, v);
    cout << "ashl R       = " << r2 << "  overflow = " << v << endl;

    Reg small("11110110");   // -10
    r2 = ashl(small, v);
    cout << "ashl 11110110 (-10) = " << r2 << " (" << signedValue(r2) << ")  overflow = " << v << endl;

    cout << "\n4-bit combinational shifter (A = 1011, serial inputs IR = 0, IL = 1):" << endl;
    bitset<4> A("1011");
    cout << "  S = 0 (shift right): H = " << shifter4(A, 0, 0, 1) << endl;
    cout << "  S = 1 (shift left) : H = " << shifter4(A, 1, 0, 1) << endl;
    return 0;
}
