// Course: CSC213 Computer Architecture
// Unit 7.2: Multiplication of Signed-Magnitude Data (Shift-and-Add Algorithm)
// Hardware algorithm from Mano: the sign is As xor Bs; the magnitudes are
// multiplied by examining Qn, adding B to A when it is 1, then shifting
// E A Q right, repeated n times. Prints the register trace.
// Build: g++ -Wall -std=c++17 ca_shift_add_multiplication.cpp -o ca_shift_add_multiplication && ./ca_shift_add_multiplication
#include <iostream>
#include <string>
using namespace std;

const int n = 5;                         // magnitude bits
const int MASK = (1 << n) - 1;

string bin(int v, int bits = n) {
    string s;
    for (int i = bits - 1; i >= 0; i--) s += ((v >> i) & 1) ? '1' : '0';
    return s;
}

void multiply(int Bs, int B, int Qs, int Q) {
    cout << "Multiply " << (Bs ? "-" : "+") << B << " x " << (Qs ? "-" : "+") << Q << endl;
    int As = Bs ^ Qs;                    // sign of product
    int A = 0, E = 0, SC = n;
    cout << "  Step         E  A      Q      SC" << endl;
    cout << "  Initial      " << E << "  " << bin(A) << "  " << bin(Q) << "  " << SC << endl;
    while (SC > 0) {
        if (Q & 1) {                     // Qn = 1: EA <- A + B
            int sum = A + B;
            E = sum >> n;
            A = sum & MASK;
            cout << "  Qn=1 add B   " << E << "  " << bin(A) << "  " << bin(Q) << endl;
        }
        // shr EAQ
        Q = (Q >> 1) | ((A & 1) << (n - 1));
        A = (A >> 1) | (E << (n - 1));
        E = 0;
        SC--;
        cout << "  shr EAQ      " << E << "  " << bin(A) << "  " << bin(Q) << "  " << SC << endl;
    }
    int product = (A << n) | Q;
    cout << "  Product = " << (As ? "-" : "+") << bin(product, 2 * n) << " = "
         << (As ? "-" : "") << product << endl << endl;
}

int main() {
    multiply(0, 23, 0, 19);     // Mano's example: 23 x 19 = 437
    multiply(1, 13, 0, 11);
    multiply(1, 31, 1, 31);
    return 0;
}
