// Course: CSC166 Object Oriented Programming
// Unit 5: Inheritance - Derived Class and Base Class, Single Inheritance
// A derived class reuses the members of its base class, adds new ones and
// overrides (redefines) a base function, calling the base version with ::.
// Build: g++ -Wall -std=c++17 oop_single_inheritance.cpp -o oop_single_inheritance && ./oop_single_inheritance
#include <iostream>
#include <string>
using namespace std;

class Employee {                          // base class
protected:
    string name;
    double basicSalary;
public:
    Employee(const string &n, double s) : name(n), basicSalary(s) {}
    double salary() const { return basicSalary; }
    void show() const { cout << "Name: " << name << ", Salary: " << salary(); }
};

class Manager : public Employee {         // derived class
    double allowance;                     // new member
public:
    Manager(const string &n, double s, double a) : Employee(n, s), allowance(a) {}
    double salary() const { return basicSalary + allowance; }  // redefinition
    void show() const {
        Employee::show();                 // call base version
        cout << " (basic " << basicSalary << " + allowance " << allowance
             << " = " << salary() << ")";
    }
};

int main() {
    Employee e("Sunil", 30000);
    Manager m("Kamala", 50000, 15000);
    e.show();
    cout << endl;
    m.show();
    cout << endl;
    return 0;
}
