// Course: CSC166 Object Oriented Programming
// Unit 6: Virtual Functions, Late Binding and Polymorphism
// Calling an overridden function through a base-class pointer: a normal
// function is bound at compile time (early binding, base version runs); a
// virtual function is bound at run time (late binding, derived version runs).
// Build: g++ -Wall -std=c++17 oop_virtual_function.cpp -o oop_virtual_function && ./oop_virtual_function
#include <iostream>
using namespace std;

class Animal {
public:
    void describe() const { cout << "I am an animal" << endl; }        // non-virtual
    virtual void speak() const { cout << "Some generic sound" << endl; } // virtual
    virtual ~Animal() {}
};

class Dog : public Animal {
public:
    void describe() const { cout << "I am a dog" << endl; }
    void speak() const override { cout << "Woof!" << endl; }
};

class Cat : public Animal {
public:
    void describe() const { cout << "I am a cat" << endl; }
    void speak() const override { cout << "Meow!" << endl; }
};

void makeItSpeak(const Animal &a) { a.speak(); }   // works through references too

int main() {
    Dog d;
    Cat c;
    Animal *zoo[] = {&d, &c};

    for (Animal *a : zoo) {
        a->describe();      // early binding: always Animal::describe
        a->speak();         // late binding: depends on actual object
    }

    cout << "Through a reference: ";
    makeItSpeak(c);

    cout << "Object slicing (pass by value loses the Dog part): ";
    Animal sliced = d;
    sliced.speak();
    return 0;
}
