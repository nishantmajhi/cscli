// Course: CSC166 Object Oriented Programming
// Unit 3: Classes & Objects - Memory Allocation for Objects
// Each object gets its own copy of the data members, but member functions
// exist only once and are shared; static data is shared too and is not
// part of the object's size.
// Build: g++ -Wall -std=c++17 oop_memory_allocation_objects.cpp -o oop_memory_allocation_objects && ./oop_memory_allocation_objects
#include <iostream>
using namespace std;

class Item {
    int code;                 // 4 bytes per object
    double price;             // 8 bytes per object
    static int count;         // stored once, outside objects
public:
    void set(int c, double p) { code = c; price = p; count++; }
    void show() const {
        cout << "code " << code << " price " << price
             << " at address " << static_cast<const void *>(this) << endl;
    }
};
int Item::count = 0;

class Empty {};

int main() {
    Item a, b, c;
    a.set(1, 10.5);
    b.set(2, 20.0);
    c.set(3, 7.25);
    a.show();
    b.show();
    c.show();
    cout << "sizeof(Item)  = " << sizeof(Item)
         << " bytes (int + double + padding, no functions, no static)" << endl;
    cout << "sizeof(Empty) = " << sizeof(Empty)
         << " byte (every object needs a distinct address)" << endl;

    Item *arr = new Item[2];   // objects on the heap
    arr[0].set(4, 1.0);
    arr[1].set(5, 2.0);
    arr[0].show();
    arr[1].show();
    delete[] arr;
    return 0;
}
