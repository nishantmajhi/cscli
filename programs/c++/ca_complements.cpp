// Course: CSC213 Computer Architecture
// Unit 1.1: Data Representation - Complements (r's and (r-1)'s complement)
// Computes 9's and 10's complements of decimal numbers, 1's and 2's
// complements of binary numbers, and uses them to subtract (M - N) by
// adding the complement, as in Mano Ch. 3.
// Build: g++ -Wall -std=c++17 ca_complements.cpp -o ca_complements && ./ca_complements
#include <iostream>
#include <string>
using namespace std;

// (r-1)'s complement: subtract every digit from r-1
string diminishedComplement(const string &num, int r) {
    string s = num;
    for (char &c : s) c = '0' + (r - 1 - (c - '0'));
    return s;
}

// r's complement = (r-1)'s complement + 1
string radixComplement(const string &num, int r) {
    string s = diminishedComplement(num, r);
    int carry = 1;
    for (int i = (int)s.size() - 1; i >= 0 && carry; i--) {
        int d = s[i] - '0' + carry;
        carry = d / r;
        s[i] = '0' + d % r;
    }
    return s;
}

string addDigits(const string &a, const string &b, int r, int &carryOut) {
    string s = a;
    int carry = 0;
    for (int i = (int)a.size() - 1; i >= 0; i--) {
        int d = (a[i] - '0') + (b[i] - '0') + carry;
        s[i] = '0' + d % r;
        carry = d / r;
    }
    carryOut = carry;
    return s;
}

// M - N using r's complement (both strings have the same number of digits)
void subtract(const string &M, const string &N, int r) {
    int carry;
    string sum = addDigits(M, radixComplement(N, r), r, carry);
    cout << "  " << M << " - " << N << " (radix " << r << "): "
         << M << " + " << radixComplement(N, r) << " = " << (carry ? "1" : "") << sum;
    if (carry)
        cout << " -> discard end carry, result = " << sum << endl;
    else
        cout << " -> no end carry, result = -(" << r << "'s complement of " << sum
             << ") = -" << radixComplement(sum, r) << endl;
}

int main() {
    cout << "Decimal complements:" << endl;
    for (string n : {"546700", "012398", "000000"})
        cout << "  " << n << ": 9's = " << diminishedComplement(n, 10)
             << ", 10's = " << radixComplement(n, 10) << endl;

    cout << "Binary complements:" << endl;
    for (string n : {"1011000", "0101101", "0000000"})
        cout << "  " << n << ": 1's = " << diminishedComplement(n, 2)
             << ", 2's = " << radixComplement(n, 2) << endl;

    cout << "Subtraction with r's complement:" << endl;
    subtract("72532", "03250", 10);
    subtract("03250", "72532", 10);
    subtract("1010100", "1000011", 2);
    subtract("1000011", "1010100", 2);
    return 0;
}
