// Course: CSC166 Object Oriented Programming
// Unit 2: Basics of C++ Programming - Control Statements
// if-else, switch, for, while, do-while, break and continue, using a small
// menu-free example: classify numbers, print a multiplication table, and
// sum digits.
// Build: g++ -Wall -std=c++17 oop_control_statements.cpp -o oop_control_statements && ./oop_control_statements
#include <iostream>
using namespace std;

int main() {
    // if - else if - else
    int nums[] = {-4, 0, 7};
    for (int n : nums) {              // range-based for
        if (n > 0)
            cout << n << " is positive" << endl;
        else if (n < 0)
            cout << n << " is negative" << endl;
        else
            cout << n << " is zero" << endl;
    }

    // switch
    for (int day = 1; day <= 7; day += 3) {
        cout << "Day " << day << ": ";
        switch (day) {
        case 1: cout << "Sunday"; break;
        case 4: cout << "Wednesday"; break;
        case 7: cout << "Saturday"; break;
        default: cout << "Other";
        }
        cout << endl;
    }

    // for loop: multiplication table of 5
    cout << "Table of 5:";
    for (int i = 1; i <= 10; i++) cout << " " << 5 * i;
    cout << endl;

    // while loop: sum of digits
    int number = 98765, digitSum = 0;
    int t = number;
    while (t > 0) {
        digitSum += t % 10;
        t /= 10;
    }
    cout << "Sum of digits of " << number << " = " << digitSum << endl;

    // do-while runs at least once
    int k = 10;
    do {
        cout << "do-while body ran with k = " << k << endl;
    } while (k < 5);

    // break and continue
    cout << "Odd numbers below 15 (stop at 11):";
    for (int i = 1; i < 15; i++) {
        if (i % 2 == 0) continue;     // skip evens
        if (i > 11) break;            // leave loop
        cout << " " << i;
    }
    cout << endl;
    return 0;
}
