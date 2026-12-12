// Course: CSC166 Object Oriented Programming
// Unit 6: Miscellaneous C++ Features - Friend Class
// When class B is declared a friend of class A, every member function of B
// can access the private members of A. Friendship is not mutual and not
// inherited.
// Build: g++ -Wall -std=c++17 oop_friend_class.cpp -o oop_friend_class && ./oop_friend_class
#include <iostream>
using namespace std;

class Engine {
    int horsepower;
    bool running;
public:
    Engine(int hp) : horsepower(hp), running(false) {}
    friend class Mechanic;       // Mechanic may touch our private parts
};

class Mechanic {
public:
    void start(Engine &e) { e.running = true; }
    void tune(Engine &e, int extra) { e.horsepower += extra; }
    void inspect(const Engine &e) const {
        cout << "Engine: " << e.horsepower << " hp, "
             << (e.running ? "running" : "stopped") << endl;
    }
};

int main() {
    Engine e(150);
    Mechanic m;
    m.inspect(e);
    m.start(e);
    m.tune(e, 25);
    m.inspect(e);
    return 0;
}
