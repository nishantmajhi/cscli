// Course: CSC166 Object Oriented Programming
// Unit 6: Virtual Base Class (the "diamond problem")
// Without 'virtual', a class inheriting from two classes that share a base
// gets two copies of that base and accesses become ambiguous. Declaring the
// base as virtual keeps a single shared copy.
// Build: g++ -Wall -std=c++17 oop_virtual_base_class.cpp -o oop_virtual_base_class && ./oop_virtual_base_class
#include <iostream>
using namespace std;

class Person {
public:
    int id;
    Person(int i = 0) : id(i) { cout << "Person constructor (id = " << id << ")" << endl; }
};

// Non-virtual: two Person subobjects
class Teacher1 : public Person { public: Teacher1() : Person(1) {} };
class Researcher1 : public Person { public: Researcher1() : Person(2) {} };
class Professor1 : public Teacher1, public Researcher1 {};

// Virtual: one shared Person subobject
class Teacher2 : virtual public Person { public: Teacher2() : Person(1) {} };
class Researcher2 : virtual public Person { public: Researcher2() : Person(2) {} };
class Professor2 : public Teacher2, public Researcher2 {
public:
    Professor2() : Person(99) {}   // most-derived class constructs the virtual base
};

int main() {
    cout << "Without virtual base:" << endl;
    Professor1 p1;
    // cout << p1.id;              // error: ambiguous (which Person?)
    cout << "Teacher1::id = " << p1.Teacher1::id << ", Researcher1::id = " << p1.Researcher1::id << endl;
    cout << "sizeof(Professor1) = " << sizeof(Professor1) << endl;

    cout << "\nWith virtual base:" << endl;
    Professor2 p2;
    cout << "p2.id = " << p2.id << " (only one copy)" << endl;
    p2.Teacher2::id = 7;
    cout << "after setting via Teacher2, Researcher2 sees id = " << p2.Researcher2::id << endl;
    return 0;
}
