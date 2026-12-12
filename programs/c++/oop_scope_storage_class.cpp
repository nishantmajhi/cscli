// Course: CSC166 Object Oriented Programming
// Unit 2: Functions - Scope and Storage Class
// Local (automatic), static local, global (extern linkage) and register
// variables; block scope and the lifetime of each kind.
// Build: g++ -Wall -std=c++17 oop_scope_storage_class.cpp -o oop_scope_storage_class && ./oop_scope_storage_class
#include <iostream>
using namespace std;

int globalCounter = 0;            // global: whole program, lifetime = program
static int fileOnly = 7;          // static global: visible only in this file

void counter() {
    int autoVar = 0;              // automatic: recreated on every call
    static int staticVar = 0;     // static local: initialised once, keeps value
    autoVar++;
    staticVar++;
    globalCounter++;
    cout << "auto = " << autoVar << ", static = " << staticVar
         << ", global = " << globalCounter << endl;
}

int main() {
    for (int i = 0; i < 3; i++) counter();

    int x = 1;
    {                             // inner block
        int x = 2;                // hides outer x
        cout << "inner x = " << x << endl;
    }
    cout << "outer x = " << x << endl;
    cout << "file-static variable = " << fileOnly << endl;
    // 'register' was a hint to keep a variable in a CPU register; it is
    // deprecated/removed in modern C++, compilers decide this themselves.
    return 0;
}
