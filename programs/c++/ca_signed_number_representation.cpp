// Course: CSC213 Computer Architecture
// Unit 1.1: Fixed Point Representation - Representing Negative Numbers
// Shows the 8-bit signed-magnitude, signed 1's complement and signed 2's
// complement forms of several integers, and the range of each system.
// Build: g++ -Wall -std=c++17 ca_signed_number_representation.cpp -o ca_signed_number_representation && ./ca_signed_number_representation
#include <bitset>
#include <iomanip>
#include <iostream>
using namespace std;

const int N = 8;

bitset<N> signedMagnitude(int v) {
    bitset<N> b(v < 0 ? -v : v);      // magnitude in low 7 bits
    b[N - 1] = (v < 0);               // sign bit
    return b;
}
bitset<N> onesComplement(int v) {
    bitset<N> b(v < 0 ? -v : v);
    return v < 0 ? ~b : b;            // invert all bits for negatives
}
bitset<N> twosComplement(int v) {
    return bitset<N>(static_cast<unsigned>(v) & 0xFF);   // invert and add 1
}

// Interpret an 8-bit pattern in each system
int fromTwos(bitset<N> b) { return b[N - 1] ? (int)b.to_ulong() - 256 : (int)b.to_ulong(); }

int main() {
    int values[] = {0, 5, -5, 14, -14, 127, -127, -128};
    cout << setw(6) << "Value" << "  " << setw(10) << "Sign-Mag" << setw(12) << "1's comp"
         << setw(12) << "2's comp" << endl;
    for (int v : values) {
        cout << setw(6) << v << "  ";
        if (v == -128)
            cout << setw(10) << "n/a" << setw(12) << "n/a";
        else
            cout << setw(10) << signedMagnitude(v) << setw(12) << onesComplement(v);
        cout << setw(12) << twosComplement(v) << endl;
    }
    cout << "\nNegative zero: sign-magnitude " << bitset<N>(0x80)
         << ", 1's complement " << bitset<N>(0xFF) << " (2's complement has one zero)" << endl;
    cout << "Ranges for n = 8 bits:" << endl;
    cout << "  signed magnitude : -127 .. +127" << endl;
    cout << "  1's complement   : -127 .. +127" << endl;
    cout << "  2's complement   : -128 .. +127" << endl;
    cout << "Pattern 11110010 in 2's complement = " << fromTwos(bitset<N>("11110010")) << endl;
    return 0;
}
