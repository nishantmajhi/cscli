// Course: CSC166 Object Oriented Programming
// Unit 3: Classes & Objects - Default and Parameterized Constructors
// Constructors initialise objects automatically. Shows a default
// constructor, parameterized constructors, constructor overloading, a
// constructor with default arguments and the member initializer list.
// Build: g++ -Wall -std=c++17 oop_constructors.cpp -o oop_constructors && ./oop_constructors
#include <iostream>
using namespace std;

class Complex {
    double real, imag;
public:
    Complex() : real(0), imag(0) {                       // default constructor
        cout << "Default constructor called" << endl;
    }
    Complex(double r, double i) : real(r), imag(i) {     // parameterized
        cout << "Parameterized constructor called" << endl;
    }
    Complex(double r) : real(r), imag(0) {               // overloaded
        cout << "One-argument constructor called" << endl;
    }
    void show() const { cout << "  value = " << real << (imag < 0 ? " - " : " + ")
                             << (imag < 0 ? -imag : imag) << "i" << endl; }
};

class Box {
    double l, w, h;
public:
    Box(double len = 1, double wid = 1, double hei = 1)  // default arguments
        : l(len), w(wid), h(hei) {}
    double volume() const { return l * w * h; }
};

int main() {
    Complex c1;               // default
    c1.show();
    Complex c2(3, -4);        // parameterized
    c2.show();
    Complex c3 = 7.5;         // implicit call to one-argument constructor
    c3.show();

    Box b1, b2(2), b3(2, 3), b4(2, 3, 4);
    cout << "Volumes: " << b1.volume() << ", " << b2.volume() << ", "
         << b3.volume() << ", " << b4.volume() << endl;
    return 0;
}
