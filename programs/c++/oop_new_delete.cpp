// Course: CSC166 Object Oriented Programming
// Unit 2: Basics of C++ Programming - Dynamic Memory Allocation
// Allocating single variables and arrays at run time with new / new[],
// releasing them with delete / delete[], and handling allocation failure.
// Build: g++ -Wall -std=c++17 oop_new_delete.cpp -o oop_new_delete && ./oop_new_delete
// Input: number of marks, then the marks.
#include <iostream>
#include <new>
using namespace std;

int main() {
    int *p = new int(25);              // single int initialised to 25
    cout << "Dynamically allocated int: " << *p << endl;
    delete p;                          // free it
    p = nullptr;                       // avoid a dangling pointer

    int n;
    cout << "How many marks? ";
    cin >> n;
    if (n <= 0) {
        cout << "Nothing to do." << endl;
        return 0;
    }

    float *marks = new float[n];       // array whose size is known only at run time
    float total = 0;
    for (int i = 0; i < n; i++) {
        cout << "Mark " << i + 1 << ": ";
        cin >> marks[i];
        total += marks[i];
    }
    cout << "Total = " << total << ", Average = " << total / n << endl;
    delete[] marks;                    // arrays need delete[]

    // new throws std::bad_alloc on failure; nothrow returns nullptr instead
    int *huge = new (nothrow) int[1];
    if (huge == nullptr)
        cout << "Allocation failed" << endl;
    else
        cout << "nothrow allocation succeeded" << endl;
    delete[] huge;
    return 0;
}
