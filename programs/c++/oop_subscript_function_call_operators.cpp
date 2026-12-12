// Course: CSC166 Object Oriented Programming
// Unit 4: Operator Overloading - Subscript [], Function Call () and Assignment =
// A safe array class overloads [] with bounds checking (returning a
// reference so it works on the left of =), the assignment operator for
// deep copying, and () to make a "function object".
// Build: g++ -Wall -std=c++17 oop_subscript_function_call_operators.cpp -o oop_subscript_function_call_operators && ./oop_subscript_function_call_operators
#include <iostream>
using namespace std;

class SafeArray {
    int *data;
    int size;
public:
    SafeArray(int n) : data(new int[n]()), size(n) {}
    SafeArray(const SafeArray &o) : data(new int[o.size]), size(o.size) {
        for (int i = 0; i < size; i++) data[i] = o.data[i];
    }
    ~SafeArray() { delete[] data; }

    int &operator[](int i) {                 // returns reference: usable as lvalue
        if (i < 0 || i >= size) {
            cout << "Index " << i << " out of bounds! (write ignored)" << endl;
            static int dummy;       // harmless place for the bad access to go
            return dummy;
        }
        return data[i];
    }

    SafeArray &operator=(const SafeArray &o) {   // copy assignment
        if (this != &o) {                        // guard against a = a
            delete[] data;
            size = o.size;
            data = new int[size];
            for (int i = 0; i < size; i++) data[i] = o.data[i];
        }
        return *this;
    }
    int length() const { return size; }
};

class Polynomial {                           // function object: p(x)
    double a, b, c;
public:
    Polynomial(double a_, double b_, double c_) : a(a_), b(b_), c(c_) {}
    double operator()(double x) const { return a * x * x + b * x + c; }
};

int main() {
    SafeArray arr(5);
    for (int i = 0; i < arr.length(); i++) arr[i] = i * i;
    SafeArray copy(1);
    copy = arr;                              // overloaded =
    arr[0] = 100;                            // copy is unaffected
    cout << "arr :";
    for (int i = 0; i < arr.length(); i++) cout << " " << arr[i];
    cout << endl << "copy:";
    for (int i = 0; i < copy.length(); i++) cout << " " << copy[i];
    cout << endl;

    Polynomial p(1, -3, 2);                  // x^2 - 3x + 2
    for (int x = 0; x <= 3; x++) cout << "p(" << x << ") = " << p(x) << endl;

    cout << "Accessing arr[7]..." << endl;
    arr[7] = 1;                              // triggers bounds check
    return 0;
}
