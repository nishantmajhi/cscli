// Course: CSC166 Object Oriented Programming
// Unit 3: Classes & Objects - Objects as Function Arguments, Returning Objects
// Adds two Distance objects: once with a member function taking an object,
// once with a free function returning a new object.
// Build: g++ -Wall -std=c++17 oop_objects_as_arguments.cpp -o oop_objects_as_arguments && ./oop_objects_as_arguments
#include <iostream>
using namespace std;

class Distance {
    int feet;
    float inches;
public:
    Distance(int f = 0, float i = 0) : feet(f), inches(i) {}
    void show() const { cout << feet << "' " << inches << "\""; }

    // object passed as argument; result stored in *this
    void add(const Distance &d1, const Distance &d2) {
        inches = d1.inches + d2.inches;
        feet = d1.feet + d2.feet;
        while (inches >= 12) { inches -= 12; feet++; }
    }

    // returns a new object
    Distance addTo(const Distance &d) const {
        Distance r(feet + d.feet, inches + d.inches);
        while (r.inches >= 12) { r.inches -= 12; r.feet++; }
        return r;
    }
};

Distance longer(Distance a, Distance b, bool firstLonger) {  // by value
    return firstLonger ? a : b;
}

int main() {
    Distance d1(5, 9.5), d2(3, 7.25), d3;
    d3.add(d1, d2);
    cout << "d1 + d2 (add)   = "; d3.show(); cout << endl;

    Distance d4 = d1.addTo(d2);
    cout << "d1 + d2 (addTo) = "; d4.show(); cout << endl;

    Distance d5 = longer(d1, d2, true);
    cout << "returned object = "; d5.show(); cout << endl;
    return 0;
}
