// Course: CSC213 Computer Architecture
// Unit 2.1: Register Transfer Language, Register Transfer, Control Function
// Simulates registers and a common bus. Statements such as
//   T1: R2 <- R1          P: R1 <- R1 + R2         T2: R1 <- R2, R2 <- R1
// are executed only when their control function is 1, and simultaneous
// transfers all use the values from before the clock edge.
// Build: g++ -Wall -std=c++17 ca_register_transfer.cpp -o ca_register_transfer && ./ca_register_transfer
#include <bitset>
#include <cstdint>
#include <iostream>
#include <map>
#include <string>
using namespace std;

map<string, uint8_t> reg = {{"R1", 0x35}, {"R2", 0x0C}, {"R3", 0x00}, {"AR", 0x10}};
uint8_t memory[256];

void dump(const string &title) {
    cout << title << ":";
    for (auto &r : reg) cout << "  " << r.first << "=" << bitset<8>(r.second);
    cout << endl;
}

// "control: dest <- src"
void transfer(bool control, const string &dest, const string &src) {
    cout << "  [" << control << "] " << dest << " <- " << src << endl;
    if (control) reg[dest] = reg[src];
}

int main() {
    for (int i = 0; i < 256; i++) memory[i] = i * 3;
    dump("Initial");

    bool T1 = true;
    cout << "T1: R2 <- R1" << endl;
    transfer(T1, "R2", "R1");
    dump("After T1");

    bool P = false;
    cout << "P: R1 <- R1 + R2   (P = 0, so nothing happens)" << endl;
    if (P) reg["R1"] = reg["R1"] + reg["R2"];
    dump("After P ");

    P = true;
    cout << "P: R1 <- R1 + R2   (P = 1)" << endl;
    if (P) reg["R1"] = reg["R1"] + reg["R2"];
    dump("After P ");

    cout << "T2: R1 <- R3, R3 <- R1   (simultaneous exchange on one clock edge)" << endl;
    reg["R3"] = 0xAA;
    {
        uint8_t oldR1 = reg["R1"], oldR3 = reg["R3"];   // values sampled before the edge
        reg["R1"] = oldR3;
        reg["R3"] = oldR1;
    }
    dump("After T2");

    cout << "Memory transfers: R1 <- M[AR] (read), M[AR] <- R2 (write)" << endl;
    reg["R1"] = memory[reg["AR"]];
    memory[reg["AR"]] = reg["R2"];
    dump("After memory read");
    cout << "  M[AR=0x10] now holds " << (int)memory[0x10] << endl;

    // Common bus with a 2-bit select: S1 S0 chooses which register drives the bus
    string sources[4] = {"R1", "R2", "R3", "AR"};
    cout << "Common bus system (4 registers, select lines S1 S0):" << endl;
    for (int s = 0; s < 4; s++)
        cout << "  S1S0 = " << bitset<2>(s) << " -> BUS = " << sources[s]
             << " = " << bitset<8>(reg[sources[s]]) << endl;
    return 0;
}
