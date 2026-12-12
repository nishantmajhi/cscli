// Course: CSC213 Computer Architecture
// Unit 7.2: Booth Multiplication Algorithm (signed 2's complement)
// Examines Qn and Qn+1: 10 -> A <- A - B, 01 -> A <- A + B, 00/11 -> no
// operation, then arithmetic-shift-right AC Q Qn+1; repeated n times.
// Build: g++ -Wall -std=c++17 ca_booth_multiplication.cpp -o ca_booth_multiplication && ./ca_booth_multiplication
// Input (optional): two integers in the range -127..127; press Enter for the built-in examples.
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int n = 5;                                  // register width in bits

string bin(int v, int bits) {
    string s;
    for (int i = bits - 1; i >= 0; i--) s += ((v >> i) & 1) ? '1' : '0';
    return s;
}
int toSigned(long v, int bits) {
    v &= (1L << bits) - 1;
    return (v >> (bits - 1)) ? (int)(v - (1L << bits)) : (int)v;
}

long booth(int multiplicand, int multiplier, bool trace) {
    int mask = (1 << n) - 1;
    int BR = multiplicand & mask;
    int negBR = (-multiplicand) & mask;     // 2's complement of BR
    int AC = 0, QR = multiplier & mask, Qn1 = 0;
    if (trace) {
        cout << "BR = " << bin(BR, n) << " (" << multiplicand << "), QR = " << bin(QR, n)
             << " (" << multiplier << "), -BR = " << bin(negBR, n) << endl;
        cout << "Qn Qn+1  Operation      AC      QR      Qn+1 SC" << endl;
        cout << "         Initial        " << bin(AC, n) << "   " << bin(QR, n) << "   0    " << n << endl;
    }
    for (int SC = n - 1; SC >= 0; SC--) {
        int Qn = QR & 1;
        string op = "no operation ";
        if (Qn == 1 && Qn1 == 0) { AC = (AC + negBR) & mask; op = "AC <- AC - BR"; }
        else if (Qn == 0 && Qn1 == 1) { AC = (AC + BR) & mask; op = "AC <- AC + BR"; }
        if (trace)
            cout << " " << Qn << "   " << Qn1 << "    " << op << "  " << bin(AC, n) << "   " << bin(QR, n) << endl;
        // ashr AC QR Qn+1 (sign bit of AC is kept)
        Qn1 = QR & 1;
        QR = (QR >> 1) | ((AC & 1) << (n - 1));
        AC = (AC >> 1) | (AC & (1 << (n - 1)));
        if (trace)
            cout << "         ashr           " << bin(AC, n) << "   " << bin(QR, n) << "   " << Qn1 << "    " << SC << endl;
    }
    long product = toSigned(((long)AC << n) | QR, 2 * n);
    if (trace) cout << "Product AC QR = " << bin(AC, n) << bin(QR, n) << " = " << product << endl << endl;
    return product;
}

int main() {
    string line;
    cout << "Enter multiplicand and multiplier (-127..127), or press Enter for examples: ";
    getline(cin, line);
    istringstream in(line);
    int a, b;
    if (in >> a >> b && a >= -127 && a <= 127 && b >= -128 && b <= 127) {
        n = 8;
        booth(a, b, true);
        return 0;
    }
    cout << endl;
    booth(-9, -13, true);       // Mano's example with 5-bit registers: 117
    booth(7, -3, true);
    n = 8;
    // Note: a multiplicand of -128 cannot be negated in 8 bits, so real
    // hardware uses an extra AC bit for that case; we test -127..127.
    cout << "Self-check with 8-bit registers, multiplicand -127..127, multiplier -128..127: ";
    int errors = 0;
    for (int x = -127; x < 128; x++)
        for (int y = -128; y < 128; y++)
            if (booth(x, y, false) != (long)x * y) errors++;
    cout << (errors ? "FAILED" : "all correct") << endl;
    return 0;
}
