// Course: CSC166 Object Oriented Programming
// Unit 2: Basics of C++ Programming - Preprocessor Directives
// #include, #define constants and macros, conditional compilation with
// #ifdef / #ifndef / #if, and predefined macros such as __LINE__.
// Build: g++ -Wall -std=c++17 oop_preprocessor_directives.cpp -o oop_preprocessor_directives && ./oop_preprocessor_directives
// Try also: g++ -DDEBUG oop_preprocessor_directives.cpp
#include <iostream>
using namespace std;

#define MAX_SIZE 5                 // symbolic constant
#define SQUARE(x) ((x) * (x))      // macro with argument (parenthesise!)
#define BAD_SQUARE(x) x * x        // why the parentheses matter
#define VERSION 2

int main() {
    int arr[MAX_SIZE];
    for (int i = 0; i < MAX_SIZE; i++) arr[i] = SQUARE(i + 1);

    cout << "Squares: ";
    for (int i = 0; i < MAX_SIZE; i++) cout << arr[i] << " ";
    cout << endl;

    cout << "SQUARE(2 + 3)     = " << SQUARE(2 + 3) << endl;
    cout << "BAD_SQUARE(2 + 3) = " << BAD_SQUARE(2 + 3) << "  (expands to 2 + 3 * 2 + 3)" << endl;

#ifdef DEBUG
    cout << "DEBUG is defined: extra diagnostics enabled" << endl;
#else
    cout << "DEBUG is not defined (compile with -DDEBUG to change this)" << endl;
#endif

#if VERSION >= 2
    cout << "Compiled for version " << VERSION << " or newer" << endl;
#endif

    cout << "File: " << __FILE__ << ", line: " << __LINE__ << endl;
    cout << "Compiled on " << __DATE__ << " at " << __TIME__ << endl;
    return 0;
}
