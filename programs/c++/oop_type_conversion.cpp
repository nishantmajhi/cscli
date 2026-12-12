// Course: CSC166 Object Oriented Programming
// Unit 2: Basics of C++ Programming - Type Conversion
// Implicit (automatic) conversion and promotion, explicit C-style and
// functional casts, and the C++ cast operators static_cast / const_cast /
// reinterpret_cast.
// Build: g++ -Wall -std=c++17 oop_type_conversion.cpp -o oop_type_conversion && ./oop_type_conversion
#include <iostream>
using namespace std;

int main() {
    // Implicit conversion: the "smaller" type is promoted
    int i = 7;
    double d = 2.5;
    double sum = i + d;            // i is converted to double
    cout << "int + double        : " << i << " + " << d << " = " << sum << endl;

    char ch = 'A';
    int code = ch;                 // char -> int
    cout << "char 'A' as int     : " << code << endl;

    int truncated = 9.99;          // double -> int loses the fraction (warning-free via init)
    cout << "9.99 stored in int  : " << truncated << endl;

    // Integer division vs. converting first
    int a = 7, b = 2;
    cout << "7 / 2 (int)         : " << a / b << endl;
    cout << "(double)7 / 2       : " << (double)a / b << endl;          // C-style cast
    cout << "double(7) / 2       : " << double(a) / b << endl;          // functional cast
    cout << "static_cast         : " << static_cast<double>(a) / b << endl;

    // const_cast removes constness (only safe if the object was not really const)
    int value = 10;
    const int *pc = &value;
    int *p = const_cast<int *>(pc);
    *p = 20;
    cout << "after const_cast    : value = " << value << endl;

    // reinterpret_cast views the same bytes as another type
    int number = 0x41424344;
    char *bytes = reinterpret_cast<char *>(&number);
    cout << "bytes of 0x41424344 : ";
    for (size_t k = 0; k < sizeof(number); k++) cout << bytes[k];
    cout << "  (order depends on endianness)" << endl;
    return 0;
}
