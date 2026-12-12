// Course: CSC166 Object Oriented Programming
// Unit 4: Operator Overloading - Overloading Binary Operators
// A Complex class overloads +, -, * and == as member functions, plus +=,
// and a friend operator so that "double + Complex" also works. Notes on
// the restrictions of operator overloading are in the comments.
// Build: g++ -Wall -std=c++17 oop_binary_operator_overloading.cpp -o oop_binary_operator_overloading && ./oop_binary_operator_overloading
#include <iostream>
using namespace std;

// Restrictions: cannot create new operators, cannot change precedence,
// associativity or the number of operands, at least one operand must be a
// user-defined type, and . .* :: ?: sizeof cannot be overloaded.
class Complex {
    double re, im;
public:
    Complex(double r = 0, double i = 0) : re(r), im(i) {}

    // member operator: left operand is *this
    Complex operator+(const Complex &c) const { return Complex(re + c.re, im + c.im); }
    Complex operator-(const Complex &c) const { return Complex(re - c.re, im - c.im); }
    Complex operator*(const Complex &c) const {
        return Complex(re * c.re - im * c.im, re * c.im + im * c.re);
    }
    bool operator==(const Complex &c) const { return re == c.re && im == c.im; }
    Complex &operator+=(const Complex &c) {
        re += c.re;
        im += c.im;
        return *this;
    }

    // friend operator: needed when the left operand is not a Complex
    friend Complex operator+(double d, const Complex &c) { return Complex(d + c.re, c.im); }

    void show() const { cout << re << (im < 0 ? " - " : " + ") << (im < 0 ? -im : im) << "i"; }
};

int main() {
    Complex a(3, 2), b(1, -4);
    cout << "a       = "; a.show(); cout << endl;
    cout << "b       = "; b.show(); cout << endl;
    cout << "a + b   = "; (a + b).show(); cout << endl;
    cout << "a - b   = "; (a - b).show(); cout << endl;
    cout << "a * b   = "; (a * b).show(); cout << endl;
    cout << "a + 5   = "; (a + 5).show(); cout << "   (5 converted by constructor)" << endl;
    cout << "5 + a   = "; (5 + a).show(); cout << "   (friend operator)" << endl;
    a += b;
    cout << "a += b  : "; a.show(); cout << endl;
    cout << "a == Complex(4, -2)? " << boolalpha << (a == Complex(4, -2)) << endl;
    return 0;
}
