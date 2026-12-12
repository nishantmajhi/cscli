// Course: CSC166 Object Oriented Programming
// Unit 4: Data Conversion - Basic Type to Basic Type
// Conversions between built-in types happen implicitly (by assignment and
// promotion) or explicitly with casts; shows widening, narrowing and
// rounding effects.
// Build: g++ -Wall -std=c++17 oop_conversion_basic_to_basic.cpp -o oop_conversion_basic_to_basic && ./oop_conversion_basic_to_basic
#include <iostream>
using namespace std;

int main() {
    int i = 65;
    char c = static_cast<char>(i);     // int -> char
    double d = i;                      // int -> double (widening, implicit)
    float f = 3.987654321;             // double -> float (precision lost)
    int fromDouble = static_cast<int>(7.9);   // truncation toward zero
    int negTrunc = static_cast<int>(-7.9);
    long big = 3000000000L;
    int wrapped = static_cast<int>(big);      // value does not fit
    unsigned int u = static_cast<unsigned int>(-1);
    bool b = 42;                              // any non-zero -> true

    cout << "int 65 -> char          : " << c << endl;
    cout << "int 65 -> double        : " << d << endl;
    cout.precision(10);
    cout << "3.987654321 -> float    : " << f << endl;
    cout << "7.9 -> int              : " << fromDouble << endl;
    cout << "-7.9 -> int             : " << negTrunc << endl;
    cout << "3000000000 -> int       : " << wrapped << " (out of range)" << endl;
    cout << "-1 -> unsigned int      : " << u << endl;
    cout << "42 -> bool              : " << b << endl;
    cout << "'a' + 1 (char promoted) : " << 'a' + 1 << endl;
    return 0;
}
