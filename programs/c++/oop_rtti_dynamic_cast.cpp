// Course: CSC166 Object Oriented Programming
// Unit 6: Polymorphism - Run-Time Type Information (typeid, dynamic_cast)
// typeid reports the dynamic type of a polymorphic object; dynamic_cast
// safely downcasts a base pointer (nullptr on failure) or reference
// (throws std::bad_cast on failure).
// Build: g++ -Wall -std=c++17 oop_rtti_dynamic_cast.cpp -o oop_rtti_dynamic_cast && ./oop_rtti_dynamic_cast
#include <iostream>
#include <typeinfo>
using namespace std;

class Vehicle {
public:
    virtual void move() const { cout << "Vehicle moves" << endl; }
    virtual ~Vehicle() {}
};
class Car : public Vehicle {
public:
    void move() const override { cout << "Car drives" << endl; }
    void honk() const { cout << "Car honks: Beep!" << endl; }
};
class Boat : public Vehicle {
public:
    void move() const override { cout << "Boat sails" << endl; }
    void anchor() const { cout << "Boat drops anchor" << endl; }
};

int main() {
    Vehicle *fleet[] = {new Car, new Boat, new Vehicle};
    for (Vehicle *v : fleet) {
        cout << "typeid: " << typeid(*v).name() << "  ->  ";
        v->move();
        if (Car *c = dynamic_cast<Car *>(v))          // succeeds only for Car
            c->honk();
        else if (Boat *b = dynamic_cast<Boat *>(v))
            b->anchor();
        else
            cout << "  (plain Vehicle: no downcast possible)" << endl;
    }

    cout << "typeid(*fleet[0]) == typeid(Car)? " << boolalpha
         << (typeid(*fleet[0]) == typeid(Car)) << endl;

    try {
        Vehicle &ref = *fleet[1];
        Car &car = dynamic_cast<Car &>(ref);          // Boat is not a Car
        car.honk();
    } catch (const bad_cast &e) {
        cout << "bad_cast caught: reference downcast failed (" << e.what() << ")" << endl;
    }

    for (Vehicle *v : fleet) delete v;
    return 0;
}
