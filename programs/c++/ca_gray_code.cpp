// Course: CSC213 Computer Architecture
// Unit 1.2: Other Binary Codes - Gray Code
// Binary to Gray (G = B xor (B >> 1)) and Gray to binary conversion, showing
// that successive Gray codes differ in exactly one bit.
// Build: g++ -Wall -std=c++17 ca_gray_code.cpp -o ca_gray_code && ./ca_gray_code
#include <bitset>
#include <iostream>
using namespace std;

unsigned binaryToGray(unsigned b) { return b ^ (b >> 1); }

unsigned grayToBinary(unsigned g) {
    unsigned b = g;
    while (g >>= 1) b ^= g;      // each binary bit = xor of all higher gray bits
    return b;
}

int main() {
    cout << "Dec  Binary  Gray   Bits changed from previous Gray" << endl;
    unsigned prev = 0;
    for (unsigned i = 0; i < 16; i++) {
        unsigned g = binaryToGray(i);
        cout << (i < 10 ? " " : "") << i << "   " << bitset<4>(i) << "    " << bitset<4>(g);
        if (i > 0) cout << "   " << bitset<4>(g ^ prev).count();
        cout << "   back to binary: " << bitset<4>(grayToBinary(g)) << endl;
        prev = g;
    }
    return 0;
}
