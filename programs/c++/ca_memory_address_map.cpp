// Course: CSC213 Computer Architecture
// Unit 9.1: Main Memory - RAM and ROM Chips, Memory Address Map, Connection to CPU
// Mano's example: 512 bytes of RAM built from four 128 x 8 chips and 512
// bytes of ROM from one 512 x 8 chip. Prints the memory address map and
// decodes CPU addresses to the chip select and internal address.
// Build: g++ -Wall -std=c++17 ca_memory_address_map.cpp -o ca_memory_address_map && ./ca_memory_address_map
#include <bitset>
#include <iomanip>
#include <iostream>
using namespace std;

// 10-bit address bus: bit 9 selects RAM (0) or ROM (1);
// for RAM, bits 8-7 drive a 2x4 decoder selecting one of four chips,
// bits 6-0 address a byte inside the 128-byte chip.
void decode(unsigned addr) {
    cout << "  " << setw(4) << hex << uppercase << addr << dec << " = " << bitset<10>(addr) << " -> ";
    if (addr & 0x200)
        cout << "ROM, internal address " << (addr & 0x1FF) << endl;
    else
        cout << "RAM " << ((addr >> 7) & 3) + 1 << ", internal address " << (addr & 0x7F) << endl;
}

int main() {
    cout << "Memory address map:" << endl;
    cout << "Component  Hex address   Address bus 10 9 8 7 6 5 4 3 2 1" << endl;
    const char *rows[5][3] = {{"RAM 1", "0000-007F", "0 0 0 x x x x x x x"},
                              {"RAM 2", "0080-00FF", "0 0 1 x x x x x x x"},
                              {"RAM 3", "0100-017F", "0 1 0 x x x x x x x"},
                              {"RAM 4", "0180-01FF", "0 1 1 x x x x x x x"},
                              {"ROM  ", "0200-03FF", "1 x x x x x x x x x"}};
    for (auto &r : rows) cout << r[0] << "      " << r[1] << "                 " << r[2] << endl;

    cout << "\nDecoding CPU addresses:" << endl;
    for (unsigned a : {0x000u, 0x07Fu, 0x080u, 0x123u, 0x1FFu, 0x200u, 0x3A5u}) decode(a);
    return 0;
}
