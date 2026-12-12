// Course: CSC213 Computer Architecture
// Unit 1.1: Data Representation - Binary, Octal, Hexadecimal, BCD, Alphanumeric
// Converts decimal numbers to binary/octal/hex by repeated division, encodes
// them in packed BCD (4 bits per decimal digit), and shows the ASCII codes
// of characters.
// Build: g++ -Wall -std=c++17 ca_number_systems_bcd.cpp -o ca_number_systems_bcd && ./ca_number_systems_bcd
#include <iomanip>
#include <iostream>
#include <string>
using namespace std;

// Repeated division by the radix; remainders read in reverse give the digits
string toBase(unsigned value, unsigned radix) {
    const char *digits = "0123456789ABCDEF";
    if (value == 0) return "0";
    string s;
    while (value > 0) {
        s = digits[value % radix] + s;
        value /= radix;
    }
    return s;
}

// Each decimal digit becomes its own 4-bit group (8421 code)
string toBCD(unsigned value) {
    string dec = to_string(value), s;
    for (char c : dec) {
        unsigned d = c - '0';
        for (int b = 3; b >= 0; b--) s += ((d >> b) & 1) ? '1' : '0';
        s += ' ';
    }
    return s;
}

unsigned fromBase(const string &s, unsigned radix) {   // positional weights
    unsigned v = 0;
    for (char c : s) {
        unsigned d = (c >= 'A') ? c - 'A' + 10 : c - '0';
        v = v * radix + d;
    }
    return v;
}

int main() {
    unsigned nums[] = {0, 9, 45, 255, 1993};
    cout << left << setw(8) << "Decimal" << setw(14) << "Binary" << setw(8) << "Octal"
         << setw(6) << "Hex" << "BCD" << endl;
    for (unsigned n : nums)
        cout << setw(8) << n << setw(14) << toBase(n, 2) << setw(8) << toBase(n, 8)
             << setw(6) << toBase(n, 16) << toBCD(n) << endl;

    cout << "\nBinary 101101 -> decimal " << fromBase("101101", 2) << endl;
    cout << "Hex 7F3       -> decimal " << fromBase("7F3", 16) << endl;
    cout << "Note: BCD of 45 needs 8 bits, pure binary needs only 6." << endl;

    cout << "\nAlphanumeric (ASCII) representation of \"CSIT 2\":" << endl;
    for (char c : string("CSIT 2"))
        cout << "  '" << c << "' = " << setw(4) << (int)c << " = " << toBase(c, 2) << endl;
    return 0;
}
