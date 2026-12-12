// Course: CSC166 Object Oriented Programming
// Unit 2: Basics of C++ programming - Input/Output Streams, Control Statements, Functions
// Iterative factorial: reads n with cin, multiplies n x (n-1) x ... x 2 in a
// for loop and prints the result with cout. Correct up to 20! with a 64-bit long.
// Build: g++ -Wall -std=c++17 factorial.cpp -o factorial && ./factorial
#include <iostream>
using namespace std;

long factorial(int n) {
    long product = 1;
    for (int i = n; i > 1; i--) {
        product *= i;
    }
    return product;
}

int main() {
    int num;
    cout << "Enter a number: ";
    cin >> num;

    if (num < 0) {
        cout << "Factorial of negative number can't be calculated!" << endl;
        return 1;
    }

    cout << "Factorial of " << num << " = " << factorial(num) << endl;
    return 0;
}
