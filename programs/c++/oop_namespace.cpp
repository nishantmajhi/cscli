// Course: CSC166 Object Oriented Programming
// Unit 2: Basics of C++ Programming - Namespace
// Defining namespaces to avoid name clashes, nested namespaces, the scope
// resolution operator ::, using-declarations and using-directives.
// Build: g++ -Wall -std=c++17 oop_namespace.cpp -o oop_namespace && ./oop_namespace
#include <iostream>

namespace Physics {
    const double g = 9.81;
    double weight(double mass) { return mass * g; }
}

namespace Finance {
    const double g = 0.13;          // same name, different meaning: no clash
    double tax(double amount) { return amount * g; }

    namespace Bank {                // nested namespace
        double interest(double p, double r, int t) { return p * r * t / 100; }
    }
}

int count = 100;                    // global variable

int main() {
    std::cout << "Physics::g   = " << Physics::g << std::endl;
    std::cout << "Finance::g   = " << Finance::g << std::endl;
    std::cout << "Weight of 10 kg     : " << Physics::weight(10) << " N" << std::endl;
    std::cout << "Tax on 1000         : " << Finance::tax(1000) << std::endl;
    std::cout << "Simple interest     : " << Finance::Bank::interest(1000, 5, 2) << std::endl;

    using Physics::weight;          // using-declaration: bring in one name
    std::cout << "weight(2) (using)   : " << weight(2) << std::endl;

    using namespace std;            // using-directive: bring in all names of std
    int count = 5;                  // local hides global
    cout << "local count         : " << count << endl;
    cout << "global ::count      : " << ::count << endl;
    return 0;
}
