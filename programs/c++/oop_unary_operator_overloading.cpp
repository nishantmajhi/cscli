// Course: CSC166 Object Oriented Programming
// Unit 4: Operator Overloading - Overloading Unary Operators
// Overloads unary minus, prefix ++ and postfix ++ (the dummy int parameter),
// and logical ! as member functions of a Counter/Point class.
// Build: g++ -Wall -std=c++17 oop_unary_operator_overloading.cpp -o oop_unary_operator_overloading && ./oop_unary_operator_overloading
#include <iostream>
using namespace std;

class Point {
    int x, y;
public:
    Point(int a = 0, int b = 0) : x(a), y(b) {}

    Point operator-() const { return Point(-x, -y); }     // unary minus

    Point &operator++() {                                  // prefix ++p
        ++x; ++y;
        return *this;
    }
    Point operator++(int) {                                // postfix p++
        Point old = *this;     // remember old value
        ++x; ++y;
        return old;            // return value before increment
    }
    bool operator!() const { return x == 0 && y == 0; }   // "is origin?"

    void show(const char *label) const {
        cout << label << "(" << x << ", " << y << ")" << endl;
    }
};

int main() {
    Point p(3, -5);
    p.show("p          = ");
    (-p).show("-p         = ");

    Point q = ++p;
    p.show("after ++p, p = ");
    q.show("q = ++p    = ");

    Point r = p++;
    p.show("after p++, p = ");
    r.show("r = p++    = ");

    Point o;
    cout << "!o (o is origin)? " << boolalpha << !o << endl;
    cout << "!p (p is origin)? " << !p << endl;
    return 0;
}
