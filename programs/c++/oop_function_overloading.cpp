// Course: CSC166 Object Oriented Programming
// Unit 2: Functions - Function Overloading
// Several functions share one name but differ in the number or types of
// parameters; the compiler picks the right one at compile time.
// Build: g++ -Wall -std=c++17 oop_function_overloading.cpp -o oop_function_overloading && ./oop_function_overloading
#include <iostream>
using namespace std;

const double PI = 3.14159;

double area(double radius) { return PI * radius * radius; }          // circle
double area(double length, double width) { return length * width; }   // rectangle
int area(int side) { return side * side; }                            // square
double area(double a, double b, double h) { return 0.5 * (a + b) * h; } // trapezium

void print(int x) { cout << "int    : " << x << endl; }
void print(double x) { cout << "double : " << x << endl; }
void print(const char *s) { cout << "string : " << s << endl; }

int main() {
    cout << "Circle (r = 2.0)        : " << area(2.0) << endl;
    cout << "Rectangle (4.0 x 5.5)   : " << area(4.0, 5.5) << endl;
    cout << "Square (side 6)         : " << area(6) << endl;
    cout << "Trapezium (3, 5, h = 4) : " << area(3.0, 5.0, 4.0) << endl;

    print(10);
    print(3.75);
    print("overloaded");
    return 0;
}
