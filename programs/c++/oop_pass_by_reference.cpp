// Course: CSC166 Object Oriented Programming
// Unit 2: Functions - Pass by Value, by Pointer and by Reference
// A reference is an alias for an existing variable. Passing by reference
// lets a function modify the caller's variable without pointer syntax.
// Build: g++ -Wall -std=c++17 oop_pass_by_reference.cpp -o oop_pass_by_reference && ./oop_pass_by_reference
#include <iostream>
using namespace std;

void swapByValue(int a, int b) { int t = a; a = b; b = t; }
void swapByPointer(int *a, int *b) { int t = *a; *a = *b; *b = t; }
void swapByReference(int &a, int &b) { int t = a; a = b; b = t; }

// const reference: efficient for big objects, but read-only
void minMax(const int arr[], int n, int &mn, int &mx) {
    mn = mx = arr[0];
    for (int i = 1; i < n; i++) {
        if (arr[i] < mn) mn = arr[i];
        if (arr[i] > mx) mx = arr[i];
    }
}

int main() {
    int x = 10;
    int &ref = x;                 // ref is another name for x
    ref = 20;
    cout << "x after ref = 20      : " << x << " (same address: " << (&x == &ref) << ")" << endl;

    int a = 1, b = 2;
    swapByValue(a, b);
    cout << "after swapByValue     : a = " << a << ", b = " << b << endl;
    swapByPointer(&a, &b);
    cout << "after swapByPointer   : a = " << a << ", b = " << b << endl;
    swapByReference(a, b);
    cout << "after swapByReference : a = " << a << ", b = " << b << endl;

    int data[] = {7, 3, 9, 1, 5};
    int lo, hi;
    minMax(data, 5, lo, hi);      // "returns" two values through references
    cout << "min = " << lo << ", max = " << hi << endl;
    return 0;
}
