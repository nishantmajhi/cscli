// Course: CSC166 Object Oriented Programming
// Unit 2: Functions - Return by Reference
// A function returning a reference can appear on the left side of an
// assignment. Never return a reference to a local variable.
// Build: g++ -Wall -std=c++17 oop_return_by_reference.cpp -o oop_return_by_reference && ./oop_return_by_reference
#include <iostream>
using namespace std;

int &larger(int &a, int &b) { return (a > b) ? a : b; }

int scores[5] = {50, 60, 70, 80, 90};
int &element(int index) { return scores[index]; }   // global array: safe to return

int main() {
    int x = 10, y = 25;
    larger(x, y) = 0;             // sets whichever is larger (y) to 0
    cout << "after larger(x, y) = 0 : x = " << x << ", y = " << y << endl;

    element(2) = 99;              // modify array element through the function
    cout << "scores:";
    for (int s : scores) cout << " " << s;
    cout << endl;

    int &r = element(4);
    r += 5;
    cout << "scores[4] after r += 5 : " << scores[4] << endl;
    return 0;
}
