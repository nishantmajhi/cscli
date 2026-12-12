// Course: CSC213 Computer Architecture
// Unit 1.3: Error Detection Codes - Parity Bit, Odd/Even Parity, Generator & Checker
// The generator XORs the data bits to produce an even (or odd) parity bit;
// the checker XORs data + parity and flags an error if the result is wrong.
// Shows that single-bit errors are detected but double-bit errors are not.
// Build: g++ -Wall -std=c++17 ca_parity_generator_checker.cpp -o ca_parity_generator_checker && ./ca_parity_generator_checker
#include <bitset>
#include <iostream>
using namespace std;

const int N = 7;   // 7 data bits, as in a 7-bit ASCII character

// XOR tree: 1 if the number of 1s is odd
int xorAll(bitset<N> d) {
    int p = 0;
    for (int i = 0; i < N; i++) p ^= d[i];
    return p;
}

int evenParityBit(bitset<N> d) { return xorAll(d); }      // makes total count of 1s even
int oddParityBit(bitset<N> d) { return !xorAll(d); }      // makes total count of 1s odd

// Checker for even parity: output 1 means an error was detected
int evenChecker(bitset<N> d, int p) { return xorAll(d) ^ p; }

int main() {
    bitset<N> data[] = {bitset<N>('C'), bitset<N>('S'), bitset<N>("1111111"), bitset<N>(0)};
    cout << "Data     EvenP  OddP" << endl;
    for (auto d : data)
        cout << d << "  " << evenParityBit(d) << "      " << oddParityBit(d) << endl;

    bitset<N> msg('A');
    int p = evenParityBit(msg);
    cout << "\nTransmit 'A' = " << msg << " with even parity bit " << p << endl;
    cout << "No error      : received " << msg << " -> checker = " << evenChecker(msg, p) << endl;

    bitset<N> one = msg;
    one.flip(2);
    cout << "1-bit error   : received " << one << " -> checker = " << evenChecker(one, p)
         << " (error detected)" << endl;

    bitset<N> two = msg;
    two.flip(1);
    two.flip(5);
    cout << "2-bit error   : received " << two << " -> checker = " << evenChecker(two, p)
         << " (error NOT detected)" << endl;
    return 0;
}
