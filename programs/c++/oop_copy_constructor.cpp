// Course: CSC166 Object Oriented Programming
// Unit 3 / Unit 6: Copy Constructor and the Default Copy Constructor
// The compiler-generated (default) copy constructor copies members
// bit-by-bit (shallow copy). For a class owning heap memory we write our
// own copy constructor to make a deep copy.
// Build: g++ -Wall -std=c++17 oop_copy_constructor.cpp -o oop_copy_constructor && ./oop_copy_constructor
#include <cstring>
#include <iostream>
using namespace std;

class Point {               // default copy constructor is fine here
public:
    int x, y;
    Point(int a, int b) : x(a), y(b) {}
};

class MyString {
    char *data;
public:
    MyString(const char *s) {
        data = new char[strlen(s) + 1];
        strcpy(data, s);
    }
    MyString(const MyString &other) {            // user-defined copy constructor
        data = new char[strlen(other.data) + 1]; // allocate own memory
        strcpy(data, other.data);                // deep copy
        cout << "Copy constructor: deep copy of \"" << data << "\"" << endl;
    }
    MyString &operator=(const MyString &other) = delete; // keep the example focused
    ~MyString() { delete[] data; }
    void setChar(int i, char c) { data[i] = c; }
    void show(const char *label) const { cout << label << data << endl; }
};

void printByValue(MyString s) { s.show("  inside function: "); }  // copy made here

int main() {
    Point p1(3, 4);
    Point p2 = p1;          // default (member-wise) copy constructor
    p2.x = 10;
    cout << "p1 = (" << p1.x << ", " << p1.y << "), p2 = (" << p2.x << ", " << p2.y << ")" << endl;

    MyString a("hello");
    MyString b(a);          // copy constructor: explicit form
    b.setChar(0, 'J');      // changing b must not change a
    a.show("a = ");
    b.show("b = ");

    cout << "Passing object by value:" << endl;
    printByValue(a);        // copy constructor called for the parameter
    return 0;
}
