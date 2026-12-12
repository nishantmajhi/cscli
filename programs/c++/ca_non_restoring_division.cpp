// Course: CSC213 Computer Architecture
// Unit 7.2: Non-Restoring Division
// Avoids the restore step: if A is negative, shift A Q left and ADD the
// divisor; otherwise shift and SUBTRACT. Q0 = 1 when the new A >= 0.
// A final correction adds M back if the remainder is negative.
// Build: g++ -Wall -std=c++17 ca_non_restoring_division.cpp -o ca_non_restoring_division && ./ca_non_restoring_division
#include <iostream>
#include <string>
using namespace std;

const int n = 6;                 // bits in Q and M; A has n+1 bits (sign included)

string bin(int v, int bits) {
    string s;
    for (int i = bits - 1; i >= 0; i--) s += ((v >> i) & 1) ? '1' : '0';
    return s;
}

void divide(int dividend, int divisor) {
    int A = 0, Q = dividend, M = divisor;
    int amask = (1 << (n + 1)) - 1, qmask = (1 << n) - 1;
    cout << "Divide " << dividend << " by " << divisor << "  (Q = " << bin(Q, n)
         << ", M = " << bin(M, n + 1) << ")" << endl;
    cout << "  Count  Operation           A        Q" << endl;
    for (int count = n; count > 0; count--) {
        bool negative = A < 0;
        // shift A Q left as one unit (A is kept as a signed int)
        A = A * 2 + ((Q >> (n - 1)) & 1);
        Q = (Q << 1) & qmask;
        if (negative) A += M;  else A -= M;
        if (A >= 0) Q |= 1;
        cout << "  " << count << "      shl, " << (negative ? "A <- A + M" : "A <- A - M")
             << ", Q0=" << (Q & 1) << "  " << bin(A & amask, n + 1) << "  " << bin(Q, n) << endl;
    }
    if (A < 0) {
        A += M;                  // final restore of the remainder
        cout << "         remainder < 0: A <- A + M  " << bin(A & amask, n + 1) << endl;
    }
    cout << "  Quotient = " << Q << ", Remainder = " << A
         << "   (check: " << dividend / divisor << " r " << dividend % divisor << ")" << endl << endl;
}

int main() {
    divide(11, 3);
    divide(45, 7);
    divide(63, 8);
    divide(5, 9);
    return 0;
}
