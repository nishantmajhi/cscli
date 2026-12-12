// Course: CSC213 Computer Architecture
// Unit 1.2: Other Binary Codes - EBCDIC and ASCII
// Converts text between 7-bit ASCII and 8-bit EBCDIC (code page 037 subset:
// letters, digits, space and common punctuation) and prints both codes.
// Build: g++ -Wall -std=c++17 ca_ebcdic_ascii.cpp -o ca_ebcdic_ascii && ./ca_ebcdic_ascii
#include <iomanip>
#include <iostream>
#include <string>
using namespace std;

unsigned char toEBCDIC(char c) {
    if (c >= 'a' && c <= 'i') return 0x81 + (c - 'a');
    if (c >= 'j' && c <= 'r') return 0x91 + (c - 'j');
    if (c >= 's' && c <= 'z') return 0xA2 + (c - 's');
    if (c >= 'A' && c <= 'I') return 0xC1 + (c - 'A');
    if (c >= 'J' && c <= 'R') return 0xD1 + (c - 'J');
    if (c >= 'S' && c <= 'Z') return 0xE2 + (c - 'S');
    if (c >= '0' && c <= '9') return 0xF0 + (c - '0');
    switch (c) {
    case ' ': return 0x40;
    case '.': return 0x4B;
    case '(': return 0x4D;
    case '+': return 0x4E;
    case '&': return 0x50;
    case '!': return 0x5A;
    case '$': return 0x5B;
    case '*': return 0x5C;
    case ')': return 0x5D;
    case '-': return 0x60;
    case '/': return 0x61;
    case ',': return 0x6B;
    case '?': return 0x6F;
    case ':': return 0x7A;
    case '=': return 0x7E;
    }
    return 0x3F;   // EBCDIC SUB (substitute) for unsupported characters
}

char fromEBCDIC(unsigned char e) {
    for (int c = 32; c < 127; c++)
        if (toEBCDIC((char)c) == e) return (char)c;
    return '?';
}

int main() {
    string text = "Hello, CSIT 2079!";
    cout << "Char  ASCII(hex)  EBCDIC(hex)" << endl;
    string back;
    for (char c : text) {
        unsigned char e = toEBCDIC(c);
        cout << "  " << c << "      " << hex << uppercase << setw(2) << setfill('0') << (int)c
             << "          " << setw(2) << (int)e << dec << setfill(' ') << endl;
        back += fromEBCDIC(e);
    }
    cout << "Decoded back from EBCDIC: " << back << endl;
    cout << "Note: in EBCDIC letters are not contiguous (gap after I and R)," << endl
         << "and digits sort after letters, unlike ASCII." << endl;
    return 0;
}
