// Course: CSC166 Object Oriented Programming
// Unit 6: Miscellaneous C++ Features - Friend Function
// A friend function is not a member but may access private members. It is
// useful for operations that need the internals of two different classes.
// Build: g++ -Wall -std=c++17 oop_friend_function.cpp -o oop_friend_function && ./oop_friend_function
#include <iostream>
using namespace std;

class Rupees;                   // forward declaration

class Dollars {
    double amount;
public:
    Dollars(double a) : amount(a) {}
    friend bool isMoreValuable(const Dollars &d, const Rupees &r);
};

class Rupees {
    double amount;
public:
    Rupees(double a) : amount(a) {}
    friend bool isMoreValuable(const Dollars &d, const Rupees &r);
    friend void show(const Rupees &r);       // friend of one class
};

const double RATE = 133.0;      // Rs per dollar

// Friend of both classes: can read both private 'amount's
bool isMoreValuable(const Dollars &d, const Rupees &r) {
    return d.amount * RATE > r.amount;
}

void show(const Rupees &r) { cout << "Rs. " << r.amount << endl; }

int main() {
    Dollars d(10);
    Rupees r(1200);
    show(r);
    cout << "Is $10 worth more than Rs. 1200? "
         << (isMoreValuable(d, r) ? "Yes" : "No") << endl;
    return 0;
}
