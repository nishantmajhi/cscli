// Course: CSC166 Object Oriented Programming
// Unit 5: Inheritance - Hybrid Inheritance
// Combines multilevel and multiple inheritance:
//   Student -> Test (multilevel), and Result derives from both Test and Sports.
// Build: g++ -Wall -std=c++17 oop_hybrid_inheritance.cpp -o oop_hybrid_inheritance && ./oop_hybrid_inheritance
#include <iostream>
#include <string>
using namespace std;

class Student {
protected:
    int roll;
public:
    Student(int r) : roll(r) {}
};

class Test : public Student {
protected:
    float part1, part2;
public:
    Test(int r, float a, float b) : Student(r), part1(a), part2(b) {}
};

class Sports {
protected:
    float score;
public:
    Sports(float s) : score(s) {}
};

class Result : public Test, public Sports {   // multiple + multilevel = hybrid
public:
    Result(int r, float a, float b, float s) : Test(r, a, b), Sports(s) {}
    void display() const {
        cout << "Roll number : " << roll << endl;
        cout << "Test marks  : " << part1 << " + " << part2 << endl;
        cout << "Sports score: " << score << endl;
        cout << "Grand total : " << part1 + part2 + score << endl;
    }
};

int main() {
    Result r(21, 72.5, 64, 8);
    r.display();
    return 0;
}
