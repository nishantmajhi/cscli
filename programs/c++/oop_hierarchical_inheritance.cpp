// Course: CSC166 Object Oriented Programming
// Unit 5: Inheritance - Hierarchical Inheritance
// Several classes derived from one base class (Shape -> Rectangle,
// Triangle, Circle), each adding its own data.
// Build: g++ -Wall -std=c++17 oop_hierarchical_inheritance.cpp -o oop_hierarchical_inheritance && ./oop_hierarchical_inheritance
#include <iostream>
#include <string>
using namespace std;

class Shape {
protected:
    string color;
public:
    Shape(const string &c) : color(c) {}
    void showColor() const { cout << "  color: " << color << endl; }
};

class Rectangle : public Shape {
    double l, w;
public:
    Rectangle(const string &c, double a, double b) : Shape(c), l(a), w(b) {}
    void show() const { cout << "Rectangle area " << l * w << endl; showColor(); }
};

class Triangle : public Shape {
    double b, h;
public:
    Triangle(const string &c, double base, double height) : Shape(c), b(base), h(height) {}
    void show() const { cout << "Triangle area " << 0.5 * b * h << endl; showColor(); }
};

class Circle : public Shape {
    double r;
public:
    Circle(const string &c, double rad) : Shape(c), r(rad) {}
    void show() const { cout << "Circle area " << 3.14159 * r * r << endl; showColor(); }
};

int main() {
    Rectangle rect("red", 4, 5);
    Triangle tri("green", 6, 3);
    Circle cir("blue", 2);
    rect.show();
    tri.show();
    cir.show();
    return 0;
}
