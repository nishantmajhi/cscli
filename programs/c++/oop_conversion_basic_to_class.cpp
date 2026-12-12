// Course: CSC166 Object Oriented Programming
// Unit 4: Data Conversion - Basic Type to User-Defined (Class) Type
// A one-argument constructor converts a basic type to a class object. The
// 'explicit' keyword prevents unwanted implicit conversion.
// Build: g++ -Wall -std=c++17 oop_conversion_basic_to_class.cpp -o oop_conversion_basic_to_class && ./oop_conversion_basic_to_class
#include <iostream>
using namespace std;

class Distance {             // stores feet and inches
    int feet;
    double inches;
public:
    Distance() : feet(0), inches(0) {}
    Distance(double meters) {          // conversion constructor: double -> Distance
        double totalFeet = meters * 3.280833;
        feet = static_cast<int>(totalFeet);
        inches = 12 * (totalFeet - feet);
    }
    void show() const { cout << feet << "' " << inches << "\"" << endl; }
};

class Time {
    int h, m;
public:
    explicit Time(int minutes) : h(minutes / 60), m(minutes % 60) {}  // explicit only
    void show() const { cout << h << " h " << m << " min" << endl; }
};

int main() {
    Distance d1 = 2.35;         // implicit conversion via constructor
    cout << "2.35 m  = "; d1.show();
    Distance d2;
    d2 = 1.0;                   // also converts on assignment
    cout << "1.00 m  = "; d2.show();

    Time t(135);                // explicit constructor: direct initialisation ok
    cout << "135 min = "; t.show();
    // Time t2 = 135;           // error: constructor is explicit
    Time t3 = Time(90);         // explicit conversion
    cout << "90 min  = "; t3.show();
    return 0;
}
