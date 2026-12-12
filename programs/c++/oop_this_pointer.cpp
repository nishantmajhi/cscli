// Course: CSC166 Object Oriented Programming
// Unit 6: Miscellaneous C++ Features - The this Pointer
// 'this' points to the object a member function was called on. Used to
// resolve name clashes, to return the object itself (method chaining) and
// to compare objects.
// Build: g++ -Wall -std=c++17 oop_this_pointer.cpp -o oop_this_pointer && ./oop_this_pointer
#include <iostream>
#include <string>
using namespace std;

class Person {
    string name;
    int age;
public:
    Person &setName(const string &name) {
        this->name = name;      // this->name is the member, name the parameter
        return *this;           // return the object for chaining
    }
    Person &setAge(int age) {
        this->age = age;
        return *this;
    }
    const Person &older(const Person &other) const {
        return (other.age > age) ? other : *this;
    }
    bool isSameAs(const Person &other) const { return this == &other; }
    void show() const {
        cout << name << " (" << age << ") at " << static_cast<const void *>(this) << endl;
    }
};

int main() {
    Person p, q;
    p.setName("Gita").setAge(30);   // chained calls
    q.setName("Ramesh").setAge(45);
    p.show();
    q.show();

    cout << "Older person: ";
    p.older(q).show();
    cout << "p is same as p? " << boolalpha << p.isSameAs(p) << endl;
    cout << "p is same as q? " << p.isSameAs(q) << endl;
    return 0;
}
