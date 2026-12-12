// Course: CSC166 Object Oriented Programming
// Unit 6: Assignment and Copy Initialization
// "T b = a;" and "T b(a);" call the copy constructor (a new object is
// created), while "b = a;" on an existing object calls operator=. Both
// are written here to show when each runs.
// Build: g++ -Wall -std=c++17 oop_assignment_vs_copy_initialization.cpp -o oop_assignment_vs_copy_initialization && ./oop_assignment_vs_copy_initialization
#include <iostream>
using namespace std;

class Alpha {
    int data;
public:
    Alpha(int d = 0) : data(d) { cout << "  constructor(" << data << ")" << endl; }
    Alpha(const Alpha &a) : data(a.data) { cout << "  copy constructor" << endl; }
    Alpha &operator=(const Alpha &a) {
        cout << "  assignment operator" << endl;
        data = a.data;
        return *this;                 // allows a = b = c
    }
    int get() const { return data; }
};

Alpha makeAlpha(int v) { return Alpha(v); }   // copy usually elided by the compiler

int main() {
    cout << "Alpha a(10);" << endl;
    Alpha a(10);
    cout << "Alpha b = a;   (copy initialization)" << endl;
    Alpha b = a;
    cout << "Alpha c(a);    (copy initialization)" << endl;
    Alpha c(a);
    cout << "Alpha d;" << endl;
    Alpha d;
    cout << "d = a;         (assignment)" << endl;
    d = a;
    cout << "b = c = d;     (chained assignment)" << endl;
    b = c = d;
    cout << "Alpha e = makeAlpha(5);" << endl;
    Alpha e = makeAlpha(5);
    cout << "values: " << a.get() << " " << b.get() << " " << c.get() << " "
         << d.get() << " " << e.get() << endl;
    return 0;
}
