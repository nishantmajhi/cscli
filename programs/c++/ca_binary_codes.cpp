// Course: CSC213 Computer Architecture
// Unit 1.2: Other Binary Codes - Weighted Codes, Excess-3, Self-Complementing Codes
// Encodes decimal digits in the weighted 8421 (BCD), 2421 and 84-2-1 codes
// and the non-weighted Excess-3 code, then checks which codes are
// self-complementing (code of 9-d equals the bitwise complement of code d).
// Build: g++ -Wall -std=c++17 ca_binary_codes.cpp -o ca_binary_codes && ./ca_binary_codes
#include <bitset>
#include <iostream>
#include <string>
using namespace std;

// Find a 4-bit pattern for digit d using weights w (prefer the largest pattern
// for 2421 so that the code is self-complementing, as in the standard table)
int weighted(int d, const int w[4], bool preferHigh) {
    int best = -1;
    for (int p = 0; p < 16; p++) {
        int sum = 0;
        for (int i = 0; i < 4; i++)
            if (p & (8 >> i)) sum += w[i];
        if (sum == d) {
            if (best < 0) best = p;
            else if (preferHigh && d >= 5) best = p;
        }
    }
    return best;
}

int excess3(int d) { return d + 3; }

bool selfComplementing(int code[10]) {
    for (int d = 0; d < 10; d++)
        if (code[9 - d] != (~code[d] & 0xF)) return false;
    return true;
}

int main() {
    const int w8421[4] = {8, 4, 2, 1}, w2421[4] = {2, 4, 2, 1}, w84m[4] = {8, 4, -2, -1};
    int c8421[10], c2421[10], c84m[10], cx3[10];
    cout << "Digit  8421  2421  84-2-1  Excess-3" << endl;
    for (int d = 0; d < 10; d++) {
        c8421[d] = weighted(d, w8421, false);
        c2421[d] = weighted(d, w2421, true);
        c84m[d] = weighted(d, w84m, false);
        cx3[d] = excess3(d);
        cout << "  " << d << "    " << bitset<4>(c8421[d]) << "  " << bitset<4>(c2421[d])
             << "  " << bitset<4>(c84m[d]) << "    " << bitset<4>(cx3[d]) << endl;
    }
    cout << "\nSelf-complementing?" << endl;
    cout << "  8421     : " << (selfComplementing(c8421) ? "yes" : "no") << endl;
    cout << "  2421     : " << (selfComplementing(c2421) ? "yes" : "no") << endl;
    cout << "  84-2-1   : " << (selfComplementing(c84m) ? "yes" : "no") << endl;
    cout << "  Excess-3 : " << (selfComplementing(cx3) ? "yes" : "no") << endl;

    int n = 2079;
    cout << "\n" << n << " in Excess-3: ";
    for (char ch : to_string(n)) cout << bitset<4>(excess3(ch - '0')) << " ";
    cout << endl;
    return 0;
}
