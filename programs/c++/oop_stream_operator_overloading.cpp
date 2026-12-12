// Course: CSC166 Object Oriented Programming
// Unit 4 / Unit 8: Overloading the Stream Insertion (<<) and Extraction (>>) Operators
// operator<< and operator>> must be non-member (usually friend) functions
// because the left operand is a stream. Returning the stream allows chaining.
// Build: g++ -Wall -std=c++17 oop_stream_operator_overloading.cpp -o oop_stream_operator_overloading && ./oop_stream_operator_overloading
// Input: two fractions, e.g. "1/2 3/4".
#include <iostream>
using namespace std;

class Fraction {
    int num, den;
    static int gcd(int a, int b) { return b == 0 ? (a < 0 ? -a : a) : gcd(b, a % b); }
    void reduce() {
        int g = gcd(num, den);
        if (g) { num /= g; den /= g; }
        if (den < 0) { num = -num; den = -den; }
    }
public:
    Fraction(int n = 0, int d = 1) : num(n), den(d) { reduce(); }
    Fraction operator+(const Fraction &f) const { return Fraction(num * f.den + f.num * den, den * f.den); }
    Fraction operator*(const Fraction &f) const { return Fraction(num * f.num, den * f.den); }

    friend ostream &operator<<(ostream &out, const Fraction &f) {
        out << f.num;
        if (f.den != 1) out << "/" << f.den;
        return out;
    }
    friend istream &operator>>(istream &in, Fraction &f) {
        char slash;
        in >> f.num >> slash >> f.den;      // reads e.g. 3/4
        if (f.den == 0) f.den = 1;
        f.reduce();
        return in;
    }
};

int main() {
    Fraction a, b;
    cout << "Enter two fractions (like 1/2 3/4): ";
    cin >> a >> b;                           // chained extraction
    cout << "a = " << a << ", b = " << b << endl;
    cout << "a + b = " << a + b << endl;     // chained insertion
    cout << "a * b = " << a * b << endl;
    return 0;
}
