// Course: CSC166 Object Oriented Programming
// Unit 7: Function Templates with Multiple Arguments
// Templates with two type parameters, a non-type (value) parameter, and
// overloading a template with an ordinary function.
// Build: g++ -Wall -std=c++17 oop_function_template_multiple_args.cpp -o oop_function_template_multiple_args && ./oop_function_template_multiple_args
#include <iostream>
#include <string>
using namespace std;

template <typename T1, typename T2>
void showPair(const T1 &a, const T2 &b) {
    cout << "(" << a << ", " << b << ")" << endl;
}

template <typename T1, typename T2>
auto add(T1 a, T2 b) -> decltype(a + b) {   // result type depends on both
    return a + b;
}

template <typename T, int N>                // N is a non-type template parameter
T sumArray(const T (&arr)[N]) {
    T total = 0;
    for (int i = 0; i < N; i++) total += arr[i];
    return total;
}

template <typename T>
void display(T x) { cout << "template display: " << x << endl; }
void display(int x) { cout << "ordinary display(int): " << x << endl; }  // preferred for int

int main() {
    showPair(1, "one");
    showPair(string("pi"), 3.14159);
    showPair('A', 65);

    cout << "add(2, 3.5)  = " << add(2, 3.5) << endl;
    cout << "add('a', 1)  = " << add('a', 1) << endl;

    int marks[] = {10, 20, 30, 40};
    double prices[] = {1.5, 2.5, 3.0};
    cout << "sum of marks  = " << sumArray(marks) << endl;
    cout << "sum of prices = " << sumArray(prices) << endl;

    display(42);       // exact match: ordinary function wins
    display(4.2);      // template instantiated for double
    display("text");
    return 0;
}
