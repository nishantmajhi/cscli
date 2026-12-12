// Course: CSC213 Computer Architecture
// Unit 2.2: Arithmetic Microoperations - Binary Adder, Adder-Subtractor,
//           Incrementer and the 4-bit Arithmetic Circuit
// Builds a 4-bit ripple-carry adder from full adders, an adder-subtractor
// (mode M xors B), a half-adder incrementer, and Mano's arithmetic circuit
// whose outputs are selected by S1 S0 and Cin.
// Build: g++ -Wall -std=c++17 ca_arithmetic_microoperations.cpp -o ca_arithmetic_microoperations && ./ca_arithmetic_microoperations
#include <bitset>
#include <iostream>
using namespace std;

const int N = 4;
using Reg = bitset<N>;

void fullAdder(int a, int b, int c, int &sum, int &carry) {
    sum = a ^ b ^ c;
    carry = (a & b) | (b & c) | (a & c);
}

Reg rippleAdd(Reg a, Reg b, int cin, int &cout_) {
    Reg s;
    int c = cin;
    for (int i = 0; i < N; i++) {
        int sum;
        fullAdder(a[i], b[i], c, sum, c);
        s[i] = sum;
    }
    cout_ = c;
    return s;
}

// M = 0: A + B, M = 1: A + B' + 1 = A - B  (each B bit is xored with M)
Reg adderSubtractor(Reg a, Reg b, int M, int &carry) {
    Reg bx;
    for (int i = 0; i < N; i++) bx[i] = b[i] ^ M;
    return rippleAdd(a, bx, M, carry);
}

Reg increment(Reg a, int &carry) {             // chain of half adders
    Reg s;
    int c = 1;
    for (int i = 0; i < N; i++) {
        s[i] = a[i] ^ c;
        c = a[i] & c;
    }
    carry = c;
    return s;
}

// Mano Fig 4-9: Y input chosen by a 4x1 mux (B, B', 0, 1)
Reg arithmeticCircuit(Reg a, Reg b, int S1, int S0, int cin, int &carry) {
    Reg y;
    int sel = S1 * 2 + S0;
    for (int i = 0; i < N; i++)
        y[i] = (sel == 0) ? b[i] : (sel == 1) ? !b[i] : (sel == 2) ? 0 : 1;
    return rippleAdd(a, y, cin, carry);
}

int main() {
    Reg A("0111"), B("0011");   // 7 and 3
    int c;
    cout << "A = " << A << " (" << A.to_ulong() << "), B = " << B << " (" << B.to_ulong() << ")" << endl;
    cout << "Binary adder      A + B      = " << rippleAdd(A, B, 0, c) << " carry " << c << endl;
    cout << "Adder-subtractor  M=0: A + B = " << adderSubtractor(A, B, 0, c) << " carry " << c << endl;
    cout << "Adder-subtractor  M=1: A - B = " << adderSubtractor(A, B, 1, c) << " carry " << c << endl;
    cout << "Incrementer       A + 1      = " << increment(A, c) << " carry " << c << endl;
    cout << "Incrementer       1111 + 1   = " << increment(Reg("1111"), c) << " carry " << c << endl;

    const char *names[8] = {"D = A + B          (add)",
                            "D = A + B + 1      (add with carry)",
                            "D = A + B'         (subtract with borrow)",
                            "D = A + B' + 1     (subtract)",
                            "D = A              (transfer A)",
                            "D = A + 1          (increment A)",
                            "D = A - 1          (decrement A)",
                            "D = A              (transfer A)"};
    cout << "\nArithmetic circuit function table:" << endl;
    cout << "S1 S0 Cin  Output  Microoperation" << endl;
    for (int s1 = 0; s1 < 2; s1++)
        for (int s0 = 0; s0 < 2; s0++)
            for (int cin = 0; cin < 2; cin++) {
                Reg d = arithmeticCircuit(A, B, s1, s0, cin, c);
                cout << " " << s1 << "  " << s0 << "   " << cin << "   " << d << "   "
                     << names[s1 * 4 + s0 * 2 + cin] << endl;
            }
    return 0;
}
