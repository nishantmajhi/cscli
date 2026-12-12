// Course: CSC166 Object Oriented Programming
// Unit 2: Pointers - Declaration, Operators, Pointers and Arrays, Pointers and Functions
// Pointer declaration and initialisation, & and *, pointer arithmetic,
// array traversal via pointers, passing pointers and function pointers.
// Build: g++ -Wall -std=c++17 oop_pointers.cpp -o oop_pointers && ./oop_pointers
#include <iostream>
using namespace std;

void doubleAll(int *arr, int n) {         // array decays to pointer
    for (int i = 0; i < n; i++) *(arr + i) *= 2;
}

int add(int a, int b) { return a + b; }
int mul(int a, int b) { return a * b; }

int main() {
    int num = 42;
    int *ptr = &num;                      // address-of
    cout << "num = " << num << ", *ptr = " << *ptr << endl;
    *ptr = 50;                            // dereference to modify
    cout << "num after *ptr = 50: " << num << endl;

    int **pp = &ptr;                      // pointer to pointer
    cout << "**pp = " << **pp << endl;

    int arr[5] = {1, 2, 3, 4, 5};
    int *p = arr;                         // same as &arr[0]
    cout << "Array via pointer arithmetic:";
    for (int i = 0; i < 5; i++) cout << " " << *(p + i);
    cout << endl;
    cout << "p + 1 is " << sizeof(int) << " bytes after p: "
         << (reinterpret_cast<char *>(p + 1) - reinterpret_cast<char *>(p)) << endl;

    doubleAll(arr, 5);
    cout << "After doubleAll:";
    for (int *q = arr; q < arr + 5; q++) cout << " " << *q;
    cout << endl;

    int (*op)(int, int);                  // pointer to function
    op = add;
    cout << "op = add: op(6, 7) = " << op(6, 7) << endl;
    op = mul;
    cout << "op = mul: op(6, 7) = " << op(6, 7) << endl;

    int *np = nullptr;                    // null pointer: points nowhere
    cout << "np is " << (np ? "not null" : "null") << endl;
    return 0;
}
