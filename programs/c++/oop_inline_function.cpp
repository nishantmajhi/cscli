// Course: CSC166 Object Oriented Programming
// Unit 2: Functions - Inline Functions
// An inline function asks the compiler to substitute the body at the call
// site (saving call overhead for tiny functions). Member functions defined
// inside a class are implicitly inline. Compares with a macro.
// Build: g++ -Wall -std=c++17 oop_inline_function.cpp -o oop_inline_function && ./oop_inline_function
#include <iostream>
using namespace std;

#define MAX_MACRO(a, b) ((a) > (b) ? (a) : (b))

inline int maxOf(int a, int b) { return a > b ? a : b; }
inline double cube(double x) { return x * x * x; }

class Temperature {
    double celsius;
public:
    Temperature(double c) : celsius(c) {}
    double fahrenheit() const { return celsius * 9 / 5 + 32; }  // implicitly inline
};

int main() {
    cout << "maxOf(12, 30)  = " << maxOf(12, 30) << endl;
    cout << "cube(1.5)      = " << cube(1.5) << endl;
    cout << "37 C in F      = " << Temperature(37).fahrenheit() << endl;

    // Why inline functions are safer than macros: arguments are evaluated once
    int i = 5, j = 5;
    int m1 = MAX_MACRO(i++, 3);   // i++ evaluated twice
    int m2 = maxOf(j++, 3);       // j++ evaluated once
    cout << "macro : result " << m1 << ", i is now " << i << endl;
    cout << "inline: result " << m2 << ", j is now " << j << endl;
    return 0;
}
