// Course: CSC166 Object Oriented Programming
// Unit 3: Classes & Objects - Destructor
// A destructor runs automatically when an object goes out of scope or is
// deleted. Objects are destroyed in reverse order of construction.
// Build: g++ -Wall -std=c++17 oop_destructor.cpp -o oop_destructor && ./oop_destructor
#include <iostream>
#include <string>
using namespace std;

class Tracker {
    string name;
    static int alive;
public:
    Tracker(const string &n) : name(n) {
        alive++;
        cout << "Constructing " << name << " (alive: " << alive << ")" << endl;
    }
    ~Tracker() {
        alive--;
        cout << "Destroying   " << name << " (alive: " << alive << ")" << endl;
    }
};
int Tracker::alive = 0;

class Buffer {              // destructor releasing a resource
    int *mem;
    int size;
public:
    Buffer(int n) : mem(new int[n]), size(n) { cout << "Buffer of " << size << " ints allocated" << endl; }
    ~Buffer() {
        delete[] mem;
        cout << "Buffer of " << size << " ints freed" << endl;
    }
};

Tracker globalObj("global");

int main() {
    cout << "--- main starts ---" << endl;
    Tracker a("A");
    {
        Tracker b("B (inner block)");
        Buffer buf(100);
    }                                   // b and buf destroyed here
    Tracker *p = new Tracker("C (heap)");
    delete p;                           // destructor runs on delete
    Tracker d("D");
    cout << "--- main ends ---" << endl;
    return 0;                           // d then a destroyed; global after main
}
