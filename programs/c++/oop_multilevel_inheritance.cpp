// Course: CSC166 Object Oriented Programming
// Unit 5: Inheritance - Multilevel Inheritance
// Student -> Test -> Result: each level adds data and the last level uses
// members of all its ancestors.
// Build: g++ -Wall -std=c++17 oop_multilevel_inheritance.cpp -o oop_multilevel_inheritance && ./oop_multilevel_inheritance
#include <iostream>
#include <string>
using namespace std;

class Student {
protected:
    int roll;
    string name;
public:
    Student(int r, const string &n) : roll(r), name(n) {}
    void showStudent() const { cout << "Roll " << roll << ": " << name << endl; }
};

class Test : public Student {
protected:
    float sub1, sub2;
public:
    Test(int r, const string &n, float a, float b) : Student(r, n), sub1(a), sub2(b) {}
    void showMarks() const { cout << "Marks: " << sub1 << ", " << sub2 << endl; }
};

class Result : public Test {
    float total;
public:
    Result(int r, const string &n, float a, float b) : Test(r, n, a, b), total(a + b) {}
    void display() const {
        showStudent();                // from Student (grandparent)
        showMarks();                  // from Test (parent)
        cout << "Total: " << total << ", Percentage: " << total / 2 << "%" << endl;
    }
};

int main() {
    Result r(7, "Suman", 78, 91);
    r.display();
    return 0;
}
