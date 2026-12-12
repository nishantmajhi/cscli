// Course: CSC213 Computer Architecture
// Unit 7.2: Division of Signed-Magnitude Data (Restoring Division) and Divide Overflow
// Unsigned magnitudes: shift A Q left, subtract the divisor B from A; if the
// result is negative restore A (add B back) and set Q0 = 0, else Q0 = 1.
// Before dividing, the divide-overflow condition (A >= B for a double-length
// dividend in A Q) is checked. Signs: quotient As xor Bs, remainder As.
// Build: g++ -Wall -std=c++17 ca_restoring_division.cpp -o ca_restoring_division && ./ca_restoring_division
#include <iostream>
#include <string>
using namespace std;

const int n = 5;
const int MASK = (1 << n) - 1;

string bin(int v, int bits = n) {
    string s;
    for (int i = bits - 1; i >= 0; i--) s += ((v >> i) & 1) ? '1' : '0';
    return s;
}

// dividend = A:Q (2n bits), divisor = B (n bits); sign bits given separately
void divide(int dividendSign, int dividend, int Bs, int B) {
    int A = (dividend >> n) & MASK, Q = dividend & MASK;
    cout << "Divide " << (dividendSign ? "-" : "+") << dividend << " by " << (Bs ? "-" : "+") << B
         << "  (A Q = " << bin(A) << " " << bin(Q) << ", B = " << bin(B) << ")" << endl;
    if (B == 0 || A >= B) {          // quotient would not fit in n bits
        cout << "  Divide overflow (DVF = 1): high half A >= divisor" << endl << endl;
        return;
    }
    cout << "  Step               A       Q" << endl;
    for (int SC = n; SC > 0; SC--) {
        // shl AQ
        A = ((A << 1) | (Q >> (n - 1))) & ((1 << (n + 1)) - 1);   // keep the shifted-out bit (E)
        Q = (Q << 1) & MASK;
        cout << "  shl AQ             " << bin(A, n + 1) << "  " << bin(Q) << endl;
        A -= B;                      // trial subtraction
        if (A < 0) {
            A += B;                  // restore
            cout << "  A<0: restore, Q0=0 " << bin(A, n + 1) << "  " << bin(Q) << endl;
        } else {
            Q |= 1;
            cout << "  A-B>=0: Q0=1       " << bin(A, n + 1) << "  " << bin(Q) << endl;
        }
    }
    int qs = dividendSign ^ Bs;
    cout << "  Quotient  = " << (qs ? "-" : "+") << Q << " (" << bin(Q) << ")" << endl;
    cout << "  Remainder = " << (dividendSign ? "-" : "+") << A << " (" << bin(A) << ")" << endl;
    cout << "  Check: " << B << " x " << Q << " + " << A << " = " << B * Q + A << endl << endl;
}

int main() {
    divide(0, 448, 0, 17);      // Mano's example: 448 / 17 = 26 r 6
    divide(1, 100, 0, 7);
    divide(0, 23, 1, 4);
    divide(0, 800, 0, 20);      // overflow: 800/20 = 40 does not fit in 5 bits
    return 0;
}
