// Course: CSC166 Object Oriented Programming
// Unit 8: File Access Pointers - Sequential and Random Access (seekg, seekp, tellg, tellp)
// Writes fixed-size Item records, then jumps directly to record n with
// seekg() to read it and with seekp() to update it in place.
// Creates "oop_items.dat".
// Build: g++ -Wall -std=c++17 oop_file_random_access.cpp -o oop_file_random_access && ./oop_file_random_access
#include <cstring>
#include <fstream>
#include <iostream>
using namespace std;

struct Item {
    int code;
    char name[16];
    double price;
};

void showAll(fstream &f) {
    f.clear();                       // clear EOF flag from earlier reads
    f.seekg(0, ios::beg);
    Item it;
    while (f.read(reinterpret_cast<char *>(&it), sizeof(Item)))
        cout << "  " << it.code << "  " << it.name << "  " << it.price << endl;
    f.clear();
}

int main() {
    fstream f("oop_items.dat", ios::in | ios::out | ios::binary | ios::trunc);
    const char *names[] = {"Pen", "Pencil", "Eraser", "Ruler", "Stapler"};
    for (int i = 0; i < 5; i++) {
        Item it{100 + i, "", 10.0 * (i + 1)};
        strcpy(it.name, names[i]);
        f.write(reinterpret_cast<char *>(&it), sizeof(Item));
    }
    cout << "tellp() after writing = " << f.tellp() << " bytes" << endl;

    f.seekg(0, ios::end);            // file size from the get pointer
    long records = f.tellg() / static_cast<long>(sizeof(Item));
    cout << "Number of records     = " << records << endl;

    cout << "All records:" << endl;
    showAll(f);

    int n = 3;                       // read the 3rd record directly
    Item it;
    f.seekg((n - 1) * sizeof(Item), ios::beg);
    f.read(reinterpret_cast<char *>(&it), sizeof(Item));
    cout << "Record " << n << " (random read): " << it.name << " costs " << it.price << endl;

    it.price = 99.5;                 // update it in place
    f.seekp((n - 1) * sizeof(Item), ios::beg);
    f.write(reinterpret_cast<char *>(&it), sizeof(Item));

    f.seekg(-static_cast<long>(sizeof(Item)), ios::end);   // last record, relative to end
    f.read(reinterpret_cast<char *>(&it), sizeof(Item));
    cout << "Last record (seek from end): " << it.name << endl;

    cout << "After updating record " << n << ":" << endl;
    showAll(f);
    return 0;
}
