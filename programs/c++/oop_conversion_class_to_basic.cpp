// Course: CSC166 Object Oriented Programming
// Unit 4: Data Conversion - User-Defined (Class) Type to Basic Type
// A conversion (casting) operator function 'operator type()' converts an
// object to a basic type. It has no return type and no arguments.
// Build: g++ -Wall -std=c++17 oop_conversion_class_to_basic.cpp -o oop_conversion_class_to_basic && ./oop_conversion_class_to_basic
#include <iostream>
using namespace std;

class Distance {
    int feet;
    double inches;
public:
    Distance(int f, double i) : feet(f), inches(i) {}
    operator double() const {          // Distance -> double (meters)
        double totalFeet = feet + inches / 12;
        return totalFeet / 3.280833;
    }
};

class Fraction {
    int num, den;
public:
    Fraction(int n, int d) : num(n), den(d) {}
    operator double() const { return static_cast<double>(num) / den; }
    explicit operator bool() const { return num != 0; }  // only in explicit/boolean contexts
};

int main() {
    Distance d(5, 10.25);
    double meters = d;                 // implicit call of operator double()
    cout << "5' 10.25\" = " << meters << " m" << endl;
    cout << "static_cast<double>(d) = " << static_cast<double>(d) << endl;

    Fraction f(3, 8), zero(0, 5);
    double x = f;
    cout << "3/8 as double = " << x << endl;
    cout << "f * 2 = " << f * 2 << " (f converted to double)" << endl;
    if (f) cout << "3/8 is non-zero" << endl;
    if (!zero) cout << "0/5 is zero" << endl;
    return 0;
}
