// Course: CSC213 Computer Architecture
// Unit 1.1 / 7.1: Arithmetic with Complements, Overflow and Detecting Overflow
// Adds and subtracts 8-bit signed 2's complement numbers bit by bit with a
// ripple-carry adder. Overflow is detected when the carry into the sign bit
// differs from the carry out of it (V = C7 XOR C8).
// Build: g++ -Wall -std=c++17 ca_twos_complement_overflow.cpp -o ca_twos_complement_overflow && ./ca_twos_complement_overflow
#include <bitset>
#include <iomanip>
#include <iostream>
using namespace std;

const int N = 8;

struct Result {
    bitset<N> sum;
    int carryIn;      // carry into the MSB
    int carryOut;     // carry out of the MSB
    bool overflow;
};

Result add(bitset<N> a, bitset<N> b, int cin) {
    Result r;
    int carry = cin;
    for (int i = 0; i < N; i++) {           // full adder per bit
        if (i == N - 1) r.carryIn = carry;
        int s = a[i] ^ b[i] ^ carry;
        carry = (a[i] & b[i]) | (a[i] & carry) | (b[i] & carry);
        r.sum[i] = s;
    }
    r.carryOut = carry;
    r.overflow = r.carryIn != r.carryOut;
    return r;
}

int value(bitset<N> b) { return b[N - 1] ? (int)b.to_ulong() - (1 << N) : (int)b.to_ulong(); }

void show(int x, int y, bool subtract) {
    bitset<N> a(x & 0xFF), b(y & 0xFF);
    // A - B = A + (~B) + 1 : the adder-subtractor with M = 1
    Result r = subtract ? add(a, ~b, 1) : add(a, b, 0);
    cout << setw(5) << x << (subtract ? " - " : " + ") << setw(4) << y << " : "
         << a << (subtract ? " + ~" : " +  ") << b << (subtract ? "+1" : "  ") << " = " << r.sum
         << "  C7=" << r.carryIn << " C8=" << r.carryOut;
    if (r.overflow)
        cout << "  OVERFLOW (true result " << (subtract ? x - y : x + y) << " needs > 8 bits)";
    else
        cout << "  = " << value(r.sum);
    cout << endl;
}

int main() {
    cout << "8-bit 2's complement, range -128 .. +127" << endl;
    show(70, 50, false);
    show(70, 80, false);      // positive overflow
    show(-70, -80, false);    // negative overflow
    show(-70, 80, false);
    show(100, 30, true);
    show(-100, 30, true);     // overflow on subtraction
    show(30, -100, true);     // overflow on subtraction
    show(-6, -13, true);
    return 0;
}
