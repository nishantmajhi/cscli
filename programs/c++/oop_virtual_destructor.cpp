// Course: CSC166 Object Oriented Programming
// Unit 6: Virtual Destructors
// Deleting a derived object through a base pointer calls only the base
// destructor unless the base destructor is virtual (undefined behaviour and
// resource leaks otherwise).
// Build: g++ -Wall -std=c++17 oop_virtual_destructor.cpp -o oop_virtual_destructor && ./oop_virtual_destructor
#include <iostream>
using namespace std;

class BaseNV {
public:
    ~BaseNV() { cout << "  BaseNV destructor" << endl; }       // NOT virtual
};
class DerivedNV : public BaseNV {
    int *buf = new int[100];
public:
    ~DerivedNV() { delete[] buf; cout << "  DerivedNV destructor (buffer freed)" << endl; }
};

class BaseV {
public:
    virtual ~BaseV() { cout << "  BaseV destructor" << endl; } // virtual
};
class DerivedV : public BaseV {
    int *buf = new int[100];
public:
    ~DerivedV() override { delete[] buf; cout << "  DerivedV destructor (buffer freed)" << endl; }
};

int main() {
    cout << "Deleting through a base pointer with a non-virtual destructor:" << endl;
    cout << "  (deleting would skip ~DerivedNV and leak; we delete via the derived type)" << endl;
    DerivedNV *dn = new DerivedNV;
    BaseNV *bn = dn;          // delete bn; here is undefined behaviour
    (void)bn;
    delete dn;

    cout << "Deleting through a base pointer with a virtual destructor:" << endl;
    BaseV *bv = new DerivedV;
    delete bv;                // both destructors run, derived first
    return 0;
}
