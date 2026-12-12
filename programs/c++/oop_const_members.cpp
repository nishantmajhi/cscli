// Course: CSC166 Object Oriented Programming
// Unit 3: Classes & Objects - const Objects, const Member Functions and const Data
// A const member function promises not to modify the object; only const
// member functions may be called on a const object. A const data member
// must be set in the initializer list. 'mutable' members may change anyway.
// Build: g++ -Wall -std=c++17 oop_const_members.cpp -o oop_const_members && ./oop_const_members
#include <iostream>
using namespace std;

class Circle {
    const double PI;            // const data member
    double radius;
    mutable int queries;        // may change even in const functions
public:
    Circle(double r) : PI(3.14159), radius(r), queries(0) {}
    double area() const {       // const member function
        queries++;              // ok: mutable
        // radius = 5;          // error: cannot modify in const function
        return PI * radius * radius;
    }
    void setRadius(double r) { radius = r; }   // non-const
    int timesQueried() const { return queries; }
};

int main() {
    Circle c(2);
    c.setRadius(3);
    cout << "Area of c       : " << c.area() << endl;

    const Circle fixed(1);      // const object
    cout << "Area of fixed   : " << fixed.area() << endl;
    cout << "Area of fixed   : " << fixed.area() << endl;
    // fixed.setRadius(5);      // error: setRadius is not const
    cout << "fixed was queried " << fixed.timesQueried() << " times" << endl;
    return 0;
}
