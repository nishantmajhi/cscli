// Course: CSC166 Object Oriented Programming
// Unit 3: Classes & Objects - Dynamic Objects (new / delete with classes)
// Creating single objects and arrays of objects on the heap, accessing them
// through pointers, and an array of pointers to objects.
// Build: g++ -Wall -std=c++17 oop_dynamic_objects.cpp -o oop_dynamic_objects && ./oop_dynamic_objects
#include <iostream>
#include <string>
using namespace std;

class Book {
    string title;
    double price;
public:
    Book(const string &t = "Untitled", double p = 0) : title(t), price(p) {
        cout << "  [constructed " << title << "]" << endl;
    }
    ~Book() { cout << "  [destroyed " << title << "]" << endl; }
    void set(const string &t, double p) { title = t; price = p; }
    void show() const { cout << "  " << title << " - Rs. " << price << endl; }
};

int main() {
    cout << "Single dynamic object:" << endl;
    Book *b = new Book("C++ Primer", 1500);
    b->show();
    delete b;

    cout << "Array of dynamic objects (default constructor needed):" << endl;
    Book *shelf = new Book[2];
    shelf[0].set("Lafore OOP", 900);
    shelf[1].set("Schildt C++", 1100);
    for (int i = 0; i < 2; i++) shelf[i].show();
    delete[] shelf;             // destructor runs for each element

    cout << "Array of pointers to objects:" << endl;
    Book *list[3];
    list[0] = new Book("Networks", 700);
    list[1] = new Book("Graphics", 650);
    list[2] = new Book("Architecture", 800);
    for (Book *p : list) p->show();
    for (Book *p : list) delete p;
    return 0;
}
