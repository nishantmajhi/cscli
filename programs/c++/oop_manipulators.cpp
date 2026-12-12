// Course: CSC166 Object Oriented Programming
// Unit 2 / Unit 8: Input/Output Streams and Manipulators
// Built-in manipulators (endl, setw, setfill, setprecision, fixed,
// scientific, left/right, hex/oct/dec, showpos, boolalpha) and a
// user-defined manipulator.
// Build: g++ -Wall -std=c++17 oop_manipulators.cpp -o oop_manipulators && ./oop_manipulators
#include <iomanip>
#include <iostream>
using namespace std;

// A user-defined manipulator is just a function taking and returning ostream&
ostream &line(ostream &os) {
    return os << "----------------------------------------" << '\n';
}

// A manipulator that prints the currency symbol
ostream &rupees(ostream &os) { return os << "Rs. "; }

int main() {
    cout << line;
    cout << left << setw(10) << "Item" << right << setw(8) << "Qty" << setw(14) << "Price" << endl;
    cout << line;
    cout << fixed << setprecision(2);
    cout << left << setw(10) << "Pen" << right << setw(8) << 10 << setw(10) << rupees << 25.5 << endl;
    cout << left << setw(10) << "Notebook" << right << setw(8) << 3 << setw(10) << rupees << 120.0 << endl;
    cout << line;

    cout << "setfill('*') : " << setfill('*') << setw(10) << 42 << setfill(' ') << endl;
    cout << "scientific   : " << scientific << 12345.678 << endl;
    cout << "fixed(3)     : " << fixed << setprecision(3) << 3.14159265 << endl;
    cout << "hex 255      : " << hex << 255 << endl;
    cout << "oct 255      : " << oct << 255 << endl;
    cout << "showbase hex : " << showbase << hex << 255 << noshowbase << dec << endl;
    cout << "showpos      : " << showpos << 15 << noshowpos << endl;
    cout << "boolalpha    : " << boolalpha << (5 > 3) << " " << noboolalpha << (5 > 3) << endl;
    return 0;
}
