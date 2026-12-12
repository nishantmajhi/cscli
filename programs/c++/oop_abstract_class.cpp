// Course: CSC166 Object Oriented Programming
// Unit 6: Abstract Class and Pure Virtual Functions, Concrete Classes
// A class with at least one pure virtual function (= 0) is abstract and
// cannot be instantiated. Derived concrete classes must override it.
// Build: g++ -Wall -std=c++17 oop_abstract_class.cpp -o oop_abstract_class && ./oop_abstract_class
#include <iostream>
#include <string>
using namespace std;

class Shape {                                   // abstract base class
public:
    virtual double area() const = 0;            // pure virtual functions
    virtual double perimeter() const = 0;
    virtual string name() const = 0;
    void report() const {                       // ordinary function using the interface
        cout << name() << ": area = " << area() << ", perimeter = " << perimeter() << endl;
    }
    virtual ~Shape() {}
};

class Rectangle : public Shape {                // concrete class
    double l, w;
public:
    Rectangle(double a, double b) : l(a), w(b) {}
    double area() const override { return l * w; }
    double perimeter() const override { return 2 * (l + w); }
    string name() const override { return "Rectangle"; }
};

class Circle : public Shape {
    double r;
public:
    Circle(double rad) : r(rad) {}
    double area() const override { return 3.14159 * r * r; }
    double perimeter() const override { return 2 * 3.14159 * r; }
    string name() const override { return "Circle"; }
};

class Square : public Rectangle {
public:
    Square(double s) : Rectangle(s, s) {}
    string name() const override { return "Square"; }
};

int main() {
    // Shape s;                 // error: cannot create an object of an abstract class
    Shape *shapes[] = {new Rectangle(4, 6), new Circle(3), new Square(5)};
    double total = 0;
    for (Shape *s : shapes) {
        s->report();
        total += s->area();
    }
    cout << "Total area = " << total << endl;
    for (Shape *s : shapes) delete s;
    return 0;
}
