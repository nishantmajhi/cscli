// Course: CSC213 Computer Architecture
// Unit 7.1: Addition and Subtraction with Signed-Magnitude Data
// Implements Mano's hardware algorithm: registers A (As) and B (Bs), the
// magnitudes are added if the (effective) signs agree, otherwise B is
// subtracted from A using 2's complement and E (end carry) decides whether
// the result must be complemented. AVF flags magnitude overflow.
// Build: g++ -Wall -std=c++17 ca_signed_magnitude_add_sub.cpp -o ca_signed_magnitude_add_sub && ./ca_signed_magnitude_add_sub
#include <iostream>
using namespace std;

const int BITS = 7;                 // magnitude bits (plus a separate sign)
const int MASK = (1 << BITS) - 1;

string bin(int v) {
    string s;
    for (int i = BITS - 1; i >= 0; i--) s += ((v >> i) & 1) ? '1' : '0';
    return s;
}

void addSub(int As, int A, int Bs, int B, bool subtract) {
    cout << (As ? "-" : "+") << A << (subtract ? " - " : " + ") << (Bs ? "-" : "+") << B << ": ";
    if (subtract) Bs = !Bs;          // subtraction: complement sign of B
    int E = 0, AVF = 0;
    if (As == Bs) {                  // signs equal: add magnitudes
        int sum = A + B;
        E = sum >> BITS;
        A = sum & MASK;
        AVF = E;                     // carry out means magnitude overflow
    } else {                         // signs differ: A + B' + 1
        int sum = A + ((~B) & MASK) + 1;
        E = sum >> BITS;
        A = sum & MASK;
        if (E == 0) {                // A < B: result is in 2's complement
            A = ((~A) + 1) & MASK;   // complement it back
            As = !As;                // and flip the sign
        }
        if (A == 0) As = 0;          // avoid negative zero
    }
    cout << "E=" << E << " AVF=" << AVF << "  result = " << (As ? "-" : "+") << A
         << " (sign " << As << ", magnitude " << bin(A) << ")";
    if (AVF) cout << "  [overflow: magnitude exceeds " << MASK << "]";
    cout << endl;
}

int main() {
    cout << "Signed-magnitude, " << BITS << "-bit magnitudes" << endl;
    addSub(0, 25, 0, 40, false);
    addSub(0, 25, 1, 40, false);
    addSub(1, 25, 0, 40, false);
    addSub(1, 25, 1, 40, false);
    addSub(0, 50, 0, 20, true);
    addSub(0, 20, 0, 50, true);
    addSub(1, 20, 1, 20, true);
    addSub(0, 100, 0, 60, false);    // overflow
    return 0;
}
