// Course: CSC166 Object Oriented Programming
// Unit 3: Classes & Objects - Member Functions Defined Outside the Class
// Member functions are declared in the class and defined outside it using
// the scope resolution operator ClassName::function.
// Build: g++ -Wall -std=c++17 oop_member_function_outside_class.cpp -o oop_member_function_outside_class && ./oop_member_function_outside_class
#include <iostream>
using namespace std;

class Time {
    int hours, minutes, seconds;
public:
    void set(int h, int m, int s);   // declarations only
    void addSeconds(int s);
    void show() const;
};

void Time::set(int h, int m, int s) {
    hours = h;
    minutes = m;
    seconds = s;
}

void Time::addSeconds(int s) {
    int total = hours * 3600 + minutes * 60 + seconds + s;
    hours = (total / 3600) % 24;
    minutes = (total / 60) % 60;
    seconds = total % 60;
}

void Time::show() const {
    cout << (hours < 10 ? "0" : "") << hours << ":"
         << (minutes < 10 ? "0" : "") << minutes << ":"
         << (seconds < 10 ? "0" : "") << seconds << endl;
}

int main() {
    Time t;
    t.set(10, 59, 30);
    cout << "Start time      : ";
    t.show();
    t.addSeconds(45);
    cout << "After 45 s      : ";
    t.show();
    t.addSeconds(13 * 3600);
    cout << "After 13 h more : ";
    t.show();
    return 0;
}
