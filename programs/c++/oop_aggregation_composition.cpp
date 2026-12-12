// Course: CSC166 Object Oriented Programming
// Unit 5: Inheritance - Aggregation (and Composition)
// "has-a" relationships. Composition: a Car owns its Engine (created and
// destroyed with it). Aggregation: a Department refers to Teachers that
// exist independently. Contrast with inheritance, which is "is-a".
// Build: g++ -Wall -std=c++17 oop_aggregation_composition.cpp -o oop_aggregation_composition && ./oop_aggregation_composition
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Engine {
    int hp;
public:
    Engine(int h) : hp(h) { cout << "  Engine(" << hp << " hp) built" << endl; }
    ~Engine() { cout << "  Engine destroyed" << endl; }
    int power() const { return hp; }
};

class Car {                          // composition: Engine is part of Car
    string model;
    Engine engine;                   // member object
public:
    Car(const string &m, int hp) : model(m), engine(hp) { cout << "  Car " << model << " built" << endl; }
    ~Car() { cout << "  Car " << model << " destroyed" << endl; }
    void show() const { cout << "  " << model << " with " << engine.power() << " hp" << endl; }
};

class Teacher {
    string name;
public:
    Teacher(const string &n) : name(n) {}
    string getName() const { return name; }
};

class Department {                   // aggregation: only pointers, no ownership
    string title;
    vector<Teacher *> staff;
public:
    Department(const string &t) : title(t) {}
    void add(Teacher *t) { staff.push_back(t); }
    void show() const {
        cout << "  Department of " << title << ":";
        for (Teacher *t : staff) cout << " " << t->getName();
        cout << endl;
    }
};

int main() {
    cout << "Composition:" << endl;
    {
        Car c("Swift", 89);
        c.show();
    }                                // engine dies with the car

    cout << "Aggregation:" << endl;
    Teacher t1("Hari"), t2("Laxmi");
    {
        Department d("Computer Science");
        d.add(&t1);
        d.add(&t2);
        d.show();
    }                                // department gone, teachers remain
    cout << "  Teachers still exist: " << t1.getName() << ", " << t2.getName() << endl;
    return 0;
}
