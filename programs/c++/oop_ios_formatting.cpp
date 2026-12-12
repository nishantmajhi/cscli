// Course: CSC166 Object Oriented Programming
// Unit 8: Formatted Input/Output with ios Member Functions
// width(), precision(), fill(), setf()/unsetf() with format flags
// (left, right, internal, showpos, scientific, fixed, showpoint, uppercase,
// hex/oct/dec, showbase), compared with the equivalent manipulators.
// Build: g++ -Wall -std=c++17 oop_ios_formatting.cpp -o oop_ios_formatting && ./oop_ios_formatting
#include <iostream>
using namespace std;

int main() {
    double values[] = {3.14159, -2.5, 1234.5678};

    cout << "width(12) and fill('.'):" << endl;
    for (double v : values) {
        cout.width(12);
        cout.fill('.');
        cout << v << endl;               // width applies to next output only
    }
    cout.fill(' ');

    cout << "\nleft-justified, precision(2), fixed:" << endl;
    cout.setf(ios::left, ios::adjustfield);
    cout.setf(ios::fixed, ios::floatfield);
    cout.precision(2);
    for (double v : values) {
        cout.width(10);
        cout << v << "|" << endl;
    }

    cout << "\ninternal + showpos:" << endl;
    cout.setf(ios::internal, ios::adjustfield);
    cout.setf(ios::showpos);
    cout.width(10);
    cout << 42.0 << endl;
    cout.unsetf(ios::showpos);

    cout << "\nscientific + uppercase:" << endl;
    cout.setf(ios::scientific, ios::floatfield);
    cout.setf(ios::uppercase);
    cout << 1234.5678 << endl;
    cout.unsetf(ios::uppercase);

    cout << "\nshowpoint (general format keeps trailing zeros):" << endl;
    cout.unsetf(ios::floatfield);
    cout.precision(6);
    cout.setf(ios::showpoint);
    cout << 5.0 << endl;
    cout.unsetf(ios::showpoint);
    cout << 5.0 << "  (without showpoint)" << endl;

    cout << "\nbase flags with showbase:" << endl;
    cout.setf(ios::showbase);
    cout.setf(ios::hex, ios::basefield);
    cout << "hex: " << 255 << endl;
    cout.setf(ios::oct, ios::basefield);
    cout << "oct: " << 255 << endl;
    cout.setf(ios::dec, ios::basefield);
    cout << "dec: " << 255 << endl;
    return 0;
}
