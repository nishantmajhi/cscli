// Course: CSC213 Computer Architecture
// Unit 8.4: Priority Interrupt - Polling, Daisy-Chaining, Parallel Priority Interrupt
// Given the pending interrupt requests of four devices, finds the device to
// service by (1) software polling in priority order, (2) a daisy chain where
// the acknowledge propagates PI -> PO until a requesting device absorbs it,
// and (3) a parallel priority encoder with a mask register that produces
// the vector address (x y bits) and IST.
// Build: g++ -Wall -std=c++17 ca_priority_interrupt.cpp -o ca_priority_interrupt && ./ca_priority_interrupt
#include <bitset>
#include <iostream>
#include <string>
using namespace std;

const int N = 4;                               // device 0 has the highest priority
string names[N] = {"Disk", "Printer", "Reader", "Keyboard"};

int polling(bitset<N> req) {
    for (int d = 0; d < N; d++) {
        cout << "    poll " << names[d] << ": " << (req[d] ? "requesting" : "idle") << endl;
        if (req[d]) return d;
    }
    return -1;
}

int daisyChain(bitset<N> req) {
    int PI = 1;                                // CPU sends INTACK into device 0
    int chosen = -1;
    for (int d = 0; d < N; d++) {
        int PO = (PI && !req[d]) ? 1 : 0;      // pass the acknowledge on only if not requesting
        int VAD = PI && req[d];                // this device places its vector address on the bus
        cout << "    " << names[d] << ": PI=" << PI << " RF=" << req[d] << " PO=" << PO
             << (VAD ? "  <- puts VAD on bus" : "") << endl;
        if (VAD) chosen = d;
        PI = PO;
    }
    return chosen;
}

// Priority encoder: I0 has highest priority; outputs x y and IST (interrupt status)
void parallelPriority(bitset<N> req, bitset<N> mask, int IEN) {
    bitset<N> active = req & mask;
    int x = 0, y = 0, IST = 0;
    for (int d = 0; d < N; d++)
        if (active[d]) { x = d >> 1; y = d & 1; IST = 1; break; }
    cout << "    interrupt register = " << req << " (bit order " << names[3][0] << names[2][0]
         << names[1][0] << names[0][0] << "), mask = " << mask << ", active = " << active << endl;
    cout << "    encoder output x y = " << x << " " << y << ", IST = " << IST;
    if (IST && IEN) {
        int vector = (x << 3) | (y << 2);      // e.g. VAD = 000xy00 inserted into a fixed pattern
        cout << " -> service " << names[x * 2 + y] << ", vector address " << bitset<7>(vector) << endl;
    } else
        cout << " -> no interrupt (" << (IEN ? "none pending" : "IEN = 0") << ")" << endl;
}

int main() {
    bitset<N> req("1010");                     // Keyboard (3) and Printer (1) requesting
    cout << "Requests: Printer and Keyboard" << endl;

    cout << "1) Software polling:" << endl;
    int p = polling(req);
    cout << "   -> service " << names[p] << endl;

    cout << "2) Daisy-chain priority:" << endl;
    int d = daisyChain(req);
    cout << "   -> service " << names[d] << endl;

    cout << "3) Parallel priority interrupt:" << endl;
    parallelPriority(req, bitset<N>("1111"), 1);
    cout << "   Same requests with the Printer masked off:" << endl;
    parallelPriority(req, bitset<N>("1101"), 1);
    cout << "   Interrupts disabled (IEN = 0):" << endl;
    parallelPriority(req, bitset<N>("1111"), 0);
    return 0;
}
