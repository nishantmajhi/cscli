// Course: CSC213 Computer Architecture
// Unit 8.2-8.3: Asynchronous Data Transfer (Strobe, Handshaking) and Modes of Transfer
// Prints signal sequences for source-initiated and destination-initiated
// handshaking, then compares programmed I/O (CPU busy-waits on a flag),
// interrupt-initiated I/O and DMA by counting CPU cycles spent.
// Build: g++ -Wall -std=c++17 ca_asynchronous_data_transfer.cpp -o ca_asynchronous_data_transfer && ./ca_asynchronous_data_transfer
#include <iostream>
#include <string>
using namespace std;

void sourceInitiated(const string &data) {
    cout << "Source-initiated handshake (data valid / data accepted):" << endl;
    for (char c : data) {
        cout << "  source: place '" << c << "' on bus, data valid = 1" << endl;
        cout << "  dest  : accept data,             data accepted = 1" << endl;
        cout << "  source: data valid = 0 (bus free)" << endl;
        cout << "  dest  : data accepted = 0        (ready for next)" << endl;
    }
}

void destinationInitiated(const string &data) {
    cout << "Destination-initiated handshake (ready for data / data valid):" << endl;
    for (char c : data) {
        cout << "  dest  : ready for data = 1" << endl;
        cout << "  source: place '" << c << "' on bus, data valid = 1" << endl;
        cout << "  dest  : accept data, ready for data = 0" << endl;
        cout << "  source: data valid = 0" << endl;
    }
}

int main() {
    cout << "Strobe (one control line): source puts data, pulses strobe; the" << endl
         << "receiver latches data on the strobe edge but never confirms receipt.\n" << endl;
    sourceInitiated("AB");
    cout << endl;
    destinationInitiated("AB");

    // Device produces one byte every 100 CPU cycles; transfer 50 bytes
    const int bytes = 50, deviceDelay = 100;
    long programmed = (long)bytes * deviceDelay;          // CPU waits the whole time
    long interrupt = (long)bytes * 20;                    // ~20 cycles of ISR overhead per byte
    long dma = 2 * 20 + bytes * 1;                        // set up + completion ISR + cycle stealing
    cout << "\nCPU cycles used to read " << bytes << " bytes from a slow device:" << endl;
    cout << "  Programmed I/O (busy wait on flag) : " << programmed << endl;
    cout << "  Interrupt-initiated I/O            : " << interrupt << endl;
    cout << "  Direct memory access (cycle steal) : " << dma << endl;
    return 0;
}
