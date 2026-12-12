// Course: CSC213 Computer Architecture
// Unit 1.1: Floating Point Representation (IEEE 754 single precision)
// Encodes decimals into sign | 8-bit biased exponent | 23-bit fraction by
// hand (normalising the binary value), checks against the machine's own
// float bits, and decodes bit patterns including zero, infinity and NaN.
// Build: g++ -Wall -std=c++17 ca_floating_point_ieee754.cpp -o ca_floating_point_ieee754 && ./ca_floating_point_ieee754
#include <bitset>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <iostream>
using namespace std;

uint32_t encode(double x) {                 // manual encoding (normal numbers only)
    if (x == 0) return 0;
    uint32_t sign = x < 0;
    x = fabs(x);
    int exp = 0;
    while (x >= 2) { x /= 2; exp++; }      // normalise to 1.f x 2^exp
    while (x < 1) { x *= 2; exp--; }
    x -= 1;                                 // drop the hidden 1
    uint32_t frac = 0;
    for (int i = 0; i < 23; i++) {          // fraction bits by repeated doubling
        x *= 2;
        frac <<= 1;
        if (x >= 1) { frac |= 1; x -= 1; }
    }
    if (x >= 0.5) frac++;                   // round to nearest
    return (sign << 31) | (((uint32_t)(exp + 127) << 23) + frac);   // a carry from rounding may bump the exponent
}

void printFields(uint32_t bits) {
    bitset<32> b(bits);
    string s = b.to_string();
    cout << s.substr(0, 1) << " " << s.substr(1, 8) << " " << s.substr(9);
}

double decode(uint32_t bits) {
    int sign = bits >> 31;
    int e = (bits >> 23) & 0xFF;
    uint32_t f = bits & 0x7FFFFF;
    double value;
    if (e == 255) return f ? NAN : (sign ? -INFINITY : INFINITY);
    if (e == 0)
        value = ldexp(f / 8388608.0, -126);           // denormal: 0.f x 2^-126
    else
        value = ldexp(1 + f / 8388608.0, e - 127);    // normal: 1.f x 2^(e-127)
    return sign ? -value : value;
}

int main() {
    double tests[] = {12.375, -0.75, 0.1, 1.0, 85.125, -1234.5};
    for (double t : tests) {
        uint32_t mine = encode(t);
        float f = (float)t;
        uint32_t real;
        memcpy(&real, &f, 4);
        cout << t << ":\n  manual  : ";
        printFields(mine);
        cout << "\n  machine : ";
        printFields(real);
        cout << (mine == real ? "  (match)" : "  (MISMATCH)") << endl;
        int e = (mine >> 23) & 0xFF;
        cout << "  exponent field " << e << " -> actual exponent " << e - 127 << endl;
    }

    cout << "\nDecoding bit patterns:" << endl;
    uint32_t patterns[] = {0x00000000, 0x80000000, 0x3F800000, 0xC1460000,
                           0x7F800000, 0xFF800000, 0x7FC00000, 0x00000001};
    for (uint32_t p : patterns) {
        cout << "  ";
        printFields(p);
        cout << " = " << decode(p) << endl;
    }
    return 0;
}
