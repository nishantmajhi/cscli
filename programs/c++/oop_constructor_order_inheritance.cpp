// Course: CSC166 Object Oriented Programming
// Unit 5: Inheritance - Constructors and Destructors in Derived Classes
// Base constructors run before derived ones (in the order the bases are
// listed in the class declaration); member objects are constructed after
// bases. Destructors run in exactly the reverse order. Virtual bases first.
// Build: g++ -Wall -std=c++17 oop_constructor_order_inheritance.cpp -o oop_constructor_order_inheritance && ./oop_constructor_order_inheritance
#include <iostream>
using namespace std;

class A {
public:
    A() { cout << "A constructor" << endl; }
    ~A() { cout << "A destructor" << endl; }
};
class B {
public:
    B() { cout << "B constructor" << endl; }
    ~B() { cout << "B destructor" << endl; }
};
class V {
public:
    V(int x) { cout << "V constructor (virtual base), x = " << x << endl; }
    ~V() { cout << "V destructor" << endl; }
};
class Member {
public:
    Member() { cout << "Member object constructor" << endl; }
    ~Member() { cout << "Member object destructor" << endl; }
};

// Bases are listed as B, A: that declaration order is used. (Writing the
// initializer list in a different order would not change it; g++ -Wall
// even warns about that with -Wreorder.)
class Derived : public B, public A, virtual public V {
    Member m;
public:
    Derived() : V(5) { cout << "Derived constructor" << endl; }
    ~Derived() { cout << "Derived destructor" << endl; }
};

class Base1 {
    int value;
public:
    Base1(int v) : value(v) { cout << "Base1(" << value << ")" << endl; }
};
class Derived1 : public Base1 {       // passing arguments to base constructor
public:
    Derived1(int a, int b) : Base1(a + b) { cout << "Derived1(" << a << ", " << b << ")" << endl; }
};

int main() {
    {
        cout << "Creating Derived:" << endl;
        Derived d;
        cout << "Leaving scope:" << endl;
    }
    cout << "\nPassing arguments to the base class constructor:" << endl;
    Derived1 d1(3, 4);
    return 0;
}
