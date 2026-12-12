// Course: CSC166 Object Oriented Programming
// Unit 4: Data Conversion - User-Defined Type to User-Defined Type
// Converting Polar to Rectangular coordinates in two ways: (1) a conversion
// operator in the source class, (2) a one-argument constructor in the
// destination class. Use only one of them for a given pair to avoid ambiguity.
// Build: g++ -Wall -std=c++17 oop_conversion_class_to_class.cpp -o oop_conversion_class_to_class && ./oop_conversion_class_to_class
#include <cmath>
#include <iostream>
using namespace std;

class Rectangular;

class Polar {
    double radius, angle;   // angle in radians
public:
    Polar(double r = 0, double a = 0) : radius(r), angle(a) {}
    double getRadius() const { return radius; }
    double getAngle() const { return angle; }
    operator Rectangular() const;             // method 1: conversion operator in source
    void show() const { cout << "Polar(r = " << radius << ", theta = " << angle << " rad)" << endl; }
};

class Rectangular {
    double x, y;
public:
    Rectangular(double a = 0, double b = 0) : x(a), y(b) {}
    void show() const { cout << "Rectangular(x = " << x << ", y = " << y << ")" << endl; }
    double getX() const { return x; }
    double getY() const { return y; }
};

Polar::operator Rectangular() const {
    return Rectangular(radius * cos(angle), radius * sin(angle));
}

// Method 2: constructor in the destination class (Rectangular -> PolarB)
class PolarB {
    double radius, angle;
public:
    PolarB(const Rectangular &r)
        : radius(sqrt(r.getX() * r.getX() + r.getY() * r.getY())),
          angle(atan2(r.getY(), r.getX())) {}
    void show() const { cout << "PolarB(r = " << radius << ", theta = " << angle << " rad)" << endl; }
};

int main() {
    Polar p(10, M_PI / 6);           // 10 at 30 degrees
    p.show();
    Rectangular r = p;               // uses Polar::operator Rectangular()
    r.show();

    Rectangular r2(3, 4);
    r2.show();
    PolarB pb = r2;                  // uses PolarB(const Rectangular&)
    pb.show();
    return 0;
}
