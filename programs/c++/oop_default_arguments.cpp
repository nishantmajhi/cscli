// Course: CSC166 Object Oriented Programming
// Unit 2: Functions - Default Arguments
// Trailing parameters can have default values that are used when the caller
// omits them. Defaults must be given from right to left.
// Build: g++ -Wall -std=c++17 oop_default_arguments.cpp -o oop_default_arguments && ./oop_default_arguments
#include <iostream>
using namespace std;

// Defaults normally go in the declaration (prototype)
double simpleInterest(double principal, double rate = 5.0, int years = 1);
void drawLine(char ch = '-', int length = 30);

int main() {
    cout << "SI(1000)          = " << simpleInterest(1000) << endl;
    cout << "SI(1000, 8)       = " << simpleInterest(1000, 8) << endl;
    cout << "SI(1000, 8, 3)    = " << simpleInterest(1000, 8, 3) << endl;

    drawLine();
    drawLine('*');
    drawLine('=', 10);
    return 0;
}

double simpleInterest(double principal, double rate, int years) {
    return principal * rate * years / 100;
}

void drawLine(char ch, int length) {
    for (int i = 0; i < length; i++) cout << ch;
    cout << endl;
}
