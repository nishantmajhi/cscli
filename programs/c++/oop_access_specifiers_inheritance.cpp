// Course: CSC166 Object Oriented Programming
// Unit 5: Inheritance - Access Specifiers; Public, Protected and Private Inheritance
// Shows which base members are visible in the derived class and outside,
// for public, protected and private derivation.
//   base member  | public inh.  | protected inh. | private inh.
//   public       | public       | protected      | private
//   protected    | protected    | protected      | private
//   private      | inaccessible | inaccessible   | inaccessible
// Build: g++ -Wall -std=c++17 oop_access_specifiers_inheritance.cpp -o oop_access_specifiers_inheritance && ./oop_access_specifiers_inheritance
#include <iostream>
using namespace std;

class Base {
private:
    int priv = 1;
protected:
    int prot = 2;
public:
    int pub = 3;
    int getPriv() const { return priv; }   // private data via public function
};

class PublicDerived : public Base {
public:
    void show() const {
        // cout << priv;                 // error: private to Base
        cout << "PublicDerived sees prot = " << prot << ", pub = " << pub
             << ", priv via getter = " << getPriv() << endl;
    }
};

class ProtectedDerived : protected Base {
public:
    void show() const { cout << "ProtectedDerived sees prot = " << prot << ", pub = " << pub << endl; }
};

class PrivateDerived : private Base {
public:
    void show() const { cout << "PrivateDerived sees prot = " << prot << ", pub = " << pub << endl; }
    using Base::pub;                     // re-expose one member publicly
};

class GrandChild : public ProtectedDerived {
public:
    void show2() const { cout << "GrandChild (of protected) still sees pub = " << pub << endl; }
};

int main() {
    PublicDerived a;
    a.show();
    cout << "outside: a.pub = " << a.pub << endl;     // still public

    ProtectedDerived b;
    b.show();
    // cout << b.pub;                    // error: pub became protected

    PrivateDerived c;
    c.show();
    cout << "outside: c.pub (re-exposed with using) = " << c.pub << endl;

    GrandChild g;
    g.show2();
    return 0;
}
