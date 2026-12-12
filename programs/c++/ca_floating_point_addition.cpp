// Course: CSC213 Computer Architecture
// Unit 6.2 / 1.1: Floating Point Addition and Subtraction
// Adds IEEE-754 single precision numbers with integer operations only,
// following the four steps (also the four segments of the floating point
// adder pipeline): 1) compare exponents, 2) align mantissas,
// 3) add/subtract mantissas, 4) normalise the result.
// Build: g++ -Wall -std=c++17 ca_floating_point_addition.cpp -o ca_floating_point_addition && ./ca_floating_point_addition
#include <cstdint>
#include <cstring>
#include <iostream>
using namespace std;

uint32_t bitsOf(float f) { uint32_t u; memcpy(&u, &f, 4); return u; }
float floatOf(uint32_t u) { float f; memcpy(&f, &u, 4); return f; }

// Works for normal numbers; truncates instead of rounding to keep it simple
float fpAdd(float x, float y, bool verbose) {
    uint32_t a = bitsOf(x), b = bitsOf(y);
    int sa = a >> 31, sb = b >> 31;
    int ea = (a >> 23) & 0xFF, eb = (b >> 23) & 0xFF;
    int64_t ma = (a & 0x7FFFFF) | (ea ? 0x800000 : 0);   // restore hidden 1
    int64_t mb = (b & 0x7FFFFF) | (eb ? 0x800000 : 0);

    // Step 1: compare exponents (make operand a the one with larger exponent)
    if (eb > ea || (eb == ea && mb > ma)) { swap(sa, sb); swap(ea, eb); swap(ma, mb); }
    int diff = ea - eb;
    if (verbose) cout << "  1) exponents " << ea - 127 << " and " << eb - 127 << ", difference " << diff << endl;

    // Step 2: align the smaller mantissa by shifting right
    mb = diff > 31 ? 0 : (mb >> diff);
    if (verbose) cout << "  2) aligned mantissas: " << ma << " and " << mb << endl;

    // Step 3: add or subtract mantissas depending on the signs
    int64_t m = (sa == sb) ? ma + mb : ma - mb;
    int e = ea, s = sa;
    if (verbose) cout << "  3) " << (sa == sb ? "sum" : "difference") << " of mantissas = " << m << endl;
    if (m == 0) return 0.0f;

    // Step 4: normalise so that bit 23 is the leading 1
    while (m >= (1 << 24)) { m >>= 1; e++; }
    while (m < (1 << 23)) { m <<= 1; e--; }
    if (verbose) cout << "  4) normalised: exponent " << e - 127 << ", mantissa " << m << endl;
    return floatOf((uint32_t)s << 31 | (uint32_t)e << 23 | (uint32_t)(m & 0x7FFFFF));
}

int main() {
    float pairs[][2] = {{12.5f, 3.25f}, {0.75f, -0.375f}, {1000.0f, 0.001f}, {-6.5f, 2.0f}, {5.0f, -5.0f}};
    for (auto &p : pairs) {
        cout << p[0] << " + " << p[1] << ":" << endl;
        float r = fpAdd(p[0], p[1], true);
        cout << "  result = " << r << "   (hardware: " << p[0] + p[1] << ")" << endl;
    }
    return 0;
}
