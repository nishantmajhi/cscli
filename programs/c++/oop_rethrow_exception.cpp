// Course: CSC166 Object Oriented Programming
// Unit 7: Exception Handling - Rethrowing, Nested try Blocks, noexcept
// An inner handler does partial work and rethrows with 'throw;' for an
// outer handler; a function can be marked noexcept.
// Build: g++ -Wall -std=c++17 oop_rethrow_exception.cpp -o oop_rethrow_exception && ./oop_rethrow_exception
#include <iostream>
#include <stdexcept>
using namespace std;

int parsePositive(int x) {
    if (x <= 0) throw invalid_argument("value must be positive");
    return x;
}

void process(int x) {
    try {
        int value = parsePositive(x);
        cout << "  processing " << value << endl;
    } catch (const invalid_argument &e) {
        cout << "  process(): logging error '" << e.what() << "', rethrowing" << endl;
        throw;                          // rethrow the same exception object
    }
}

int square(int x) noexcept { return x * x; }   // promises never to throw

int main() {
    int inputs[] = {5, -2};
    for (int v : inputs) {
        try {
            process(v);
        } catch (const exception &e) {
            cout << "main(): handled '" << e.what() << "'" << endl;
        }
    }

    try {                               // nested try blocks
        try {
            throw 42;
        } catch (double) {
            cout << "inner: caught double (not reached)" << endl;
        }
    } catch (int n) {                   // int not handled inside, so it propagates out
        cout << "outer: caught int " << n << endl;
    }

    cout << "square(7) = " << square(7) << ", noexcept? " << boolalpha
         << noexcept(square(7)) << endl;
    return 0;
}
