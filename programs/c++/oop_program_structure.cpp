// Course: CSC166 Object Oriented Programming
// Unit 2: Basics of C++ Programming - Program Structure, Tokens, Data Types
// Shows the parts of a C++ program, the fundamental data types with their
// sizes and ranges, and basic console input/output with cin and cout.
// Build: g++ -Wall -std=c++17 oop_program_structure.cpp -o oop_program_structure && ./oop_program_structure
// Input: your name and age when prompted.
#include <iostream>   // preprocessor directive: header for cin/cout
#include <limits>
#include <string>
using namespace std;  // namespace declaration

const double PI = 3.14159;  // global constant (a token: identifier + literal)

int main() {           // execution starts here
    // Fundamental data types
    cout << "Type       Size(bytes)  Min .. Max" << endl;
    cout << "char       " << sizeof(char) << "            "
         << (int)numeric_limits<char>::min() << " .. " << (int)numeric_limits<char>::max() << endl;
    cout << "bool       " << sizeof(bool) << "            0 .. 1" << endl;
    cout << "short      " << sizeof(short) << "            "
         << numeric_limits<short>::min() << " .. " << numeric_limits<short>::max() << endl;
    cout << "int        " << sizeof(int) << "            "
         << numeric_limits<int>::min() << " .. " << numeric_limits<int>::max() << endl;
    cout << "long long  " << sizeof(long long) << "            "
         << numeric_limits<long long>::min() << " .. " << numeric_limits<long long>::max() << endl;
    cout << "float      " << sizeof(float) << "            "
         << numeric_limits<float>::min() << " .. " << numeric_limits<float>::max() << endl;
    cout << "double     " << sizeof(double) << "            "
         << numeric_limits<double>::min() << " .. " << numeric_limits<double>::max() << endl;

    // Console I/O: cin uses the extraction operator >>, cout the insertion operator <<
    string name;
    int age = 0;
    cout << "\nEnter your name: ";
    cin >> name;
    cout << "Enter your age: ";
    cin >> age;
    cout << "Hello, " << name << "! Next year you will be " << age + 1 << "." << endl;
    cout << "Area of a circle of radius " << age << " = " << PI * age * age << endl;
    return 0;          // 0 tells the OS the program succeeded
}
