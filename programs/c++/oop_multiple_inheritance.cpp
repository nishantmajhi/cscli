// Course: CSC166 Object Oriented Programming
// Unit 5: Inheritance - Multiple Inheritance
// A class derived from two base classes; resolving ambiguity when both
// bases have a member with the same name.
// Build: g++ -Wall -std=c++17 oop_multiple_inheritance.cpp -o oop_multiple_inheritance && ./oop_multiple_inheritance
#include <iostream>
#include <string>
using namespace std;

class Student {
protected:
    string name;
    int marks;
public:
    Student(const string &n, int m) : name(n), marks(m) {}
    void show() const { cout << "Student " << name << ", marks " << marks << endl; }
};

class Athlete {
protected:
    string sport;
    int medals;
public:
    Athlete(const string &s, int md) : sport(s), medals(md) {}
    void show() const { cout << "Athlete in " << sport << ", medals " << medals << endl; }
};

class StudentAthlete : public Student, public Athlete {
public:
    StudentAthlete(const string &n, int m, const string &s, int md)
        : Student(n, m), Athlete(s, md) {}           // call both base constructors
    double scholarship() const { return marks * 100.0 + medals * 5000.0; }
    void show() const {
        Student::show();                             // resolve ambiguity with ::
        Athlete::show();
        cout << "Scholarship: Rs. " << scholarship() << endl;
    }
};

int main() {
    StudentAthlete sa("Priya", 85, "Badminton", 3);
    sa.show();
    cout << "Calling only the Athlete part: ";
    sa.Athlete::show();
    return 0;
}
