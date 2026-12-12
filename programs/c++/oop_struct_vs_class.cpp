// Course: CSC166 Object Oriented Programming
// Unit 3: Classes & Objects - Structures and Classes
// In C++ a struct can have member functions and constructors just like a
// class; the only difference is the default access (struct: public,
// class: private) and default inheritance mode.
// Build: g++ -Wall -std=c++17 oop_struct_vs_class.cpp -o oop_struct_vs_class && ./oop_struct_vs_class
#include <iostream>
using namespace std;

struct PointS {
    int x, y;                       // public by default
    PointS(int a, int b) : x(a), y(b) {}
    void show() const { cout << "(" << x << ", " << y << ")" << endl; }
};

class PointC {
    int x, y;                       // private by default
public:
    PointC(int a, int b) : x(a), y(b) {}
    void show() const { cout << "(" << x << ", " << y << ")" << endl; }
};

int main() {
    PointS s(1, 2);
    s.x = 10;                       // allowed: public
    cout << "struct point: ";
    s.show();

    PointC c(3, 4);
    // c.x = 10;                    // error: x is private in a class
    cout << "class point : ";
    c.show();

    cout << "sizeof(PointS) = " << sizeof(PointS)
         << ", sizeof(PointC) = " << sizeof(PointC)
         << "  (same layout, only access rules differ)" << endl;
    return 0;
}
