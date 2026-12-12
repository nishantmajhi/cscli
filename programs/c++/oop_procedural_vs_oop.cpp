// Course: CSC166 Object Oriented Programming
// Unit 1: Introduction to Object Oriented Programming
// Solves the same problem (rectangle area/perimeter) in the structured style
// (data + free functions) and the object oriented style (a class that
// bundles data with its operations and hides its data).
// Build: g++ -Wall -std=c++17 oop_procedural_vs_oop.cpp -o oop_procedural_vs_oop && ./oop_procedural_vs_oop
#include <iostream>
using namespace std;

// ---------- Structured approach: data and functions are separate ----------
struct RectData {
    double length;
    double width;
};

double rectArea(const RectData &r) { return r.length * r.width; }
double rectPerimeter(const RectData &r) { return 2 * (r.length + r.width); }

// ---------- Object oriented approach: encapsulation ----------
class Rectangle {
private:                // data hiding: outside code cannot touch these
    double length;
    double width;

public:
    Rectangle(double l, double w) : length(l), width(w) {}
    double area() const { return length * width; }
    double perimeter() const { return 2 * (length + width); }
    void setLength(double l) {
        if (l > 0) length = l;   // the class protects its own invariants
    }
};

int main() {
    cout << "Structured approach" << endl;
    RectData rd = {5.0, 3.0};
    rd.length = -10;             // nothing stops invalid data
    cout << "  Area      : " << rectArea(rd) << endl;
    cout << "  Perimeter : " << rectPerimeter(rd) << endl;

    cout << "Object oriented approach" << endl;
    Rectangle r(5.0, 3.0);
    r.setLength(-10);            // rejected by the class
    cout << "  Area      : " << r.area() << endl;
    cout << "  Perimeter : " << r.perimeter() << endl;
    return 0;
}
