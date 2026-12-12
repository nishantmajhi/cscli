// Course: CSC166 Object Oriented Programming
// Unit 7: Exception Handling - try, throw and catch
// Throwing exceptions of different types, multiple catch blocks, the
// catch-all handler, exceptions thrown from functions (stack unwinding
// calls destructors), and standard exceptions.
// Build: g++ -Wall -std=c++17 oop_exception_handling.cpp -o oop_exception_handling && ./oop_exception_handling
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;

double divide(double a, double b) {
    if (b == 0) throw string("division by zero");   // throw a string object
    return a / b;
}

void checkAge(int age) {
    if (age < 0) throw age;                          // throw an int
    if (age > 150) throw out_of_range("age too large");
    cout << "  age " << age << " is valid" << endl;
}

class Guard {
public:
    Guard() { cout << "  Guard acquired" << endl; }
    ~Guard() { cout << "  Guard released (stack unwinding)" << endl; }
};

void risky() {
    Guard g;                         // destroyed even though we throw
    throw runtime_error("something went wrong in risky()");
}

int main() {
    try {
        cout << "10 / 2 = " << divide(10, 2) << endl;
        double q = divide(10, 0);                        // throws
        cout << "10 / 0 = " << q << endl;
        cout << "never printed" << endl;
    } catch (const string &msg) {
        cout << "Caught string: " << msg << endl;
    }

    int ages[] = {25, -3, 200};
    for (int a : ages) {
        try {
            checkAge(a);
        } catch (int bad) {
            cout << "  Caught int: invalid age " << bad << endl;
        } catch (const out_of_range &e) {
            cout << "  Caught out_of_range: " << e.what() << endl;
        }
    }

    try {
        risky();
    } catch (const exception &e) {   // base class catches all std exceptions
        cout << "Caught exception: " << e.what() << endl;
    }

    try {
        vector<int> v(3);
        v.at(10) = 1;                // at() checks bounds
    } catch (...) {                  // catch-all
        cout << "Caught an unknown exception (vector::at out of range)" << endl;
    }
    cout << "Program continues normally." << endl;
    return 0;
}
