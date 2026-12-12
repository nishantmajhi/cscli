// Course: CSC166 Object Oriented Programming
// Unit 3: Classes & Objects - A Simple Class and Object, Accessing Members
// Declares a class with private data and public member functions, creates
// objects and accesses members with the dot operator (and -> via pointer).
// Build: g++ -Wall -std=c++17 oop_simple_class.cpp -o oop_simple_class && ./oop_simple_class
#include <iostream>
#include <string>
using namespace std;

class Student {
private:
    int roll;
    string name;
    float marks;

public:
    void setData(int r, const string &n, float m) {
        roll = r;
        name = n;
        marks = m;
    }
    void display() const {
        cout << "Roll: " << roll << ", Name: " << name << ", Marks: " << marks << endl;
    }
    bool passed() const { return marks >= 40; }
};

int main() {
    Student s1, s2;                         // two objects of class Student
    s1.setData(1, "Anita", 78.5);
    s2.setData(2, "Bikash", 35);

    s1.display();
    s2.display();
    cout << "s1 " << (s1.passed() ? "passed" : "failed") << endl;
    cout << "s2 " << (s2.passed() ? "passed" : "failed") << endl;

    Student *ps = &s1;                      // pointer to object
    ps->setData(1, "Anita Sharma", 81);     // arrow operator
    ps->display();
    // s1.marks = 100;  // error: 'marks' is private
    return 0;
}
