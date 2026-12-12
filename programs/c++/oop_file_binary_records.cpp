// Course: CSC166 Object Oriented Programming
// Unit 8: File Handling - Writing and Reading Objects (Binary Record File)
// Stores fixed-size Student records in a binary file with write() and reads
// them back with read(); searches for a record by roll number.
// Creates "oop_students.dat".
// Build: g++ -Wall -std=c++17 oop_file_binary_records.cpp -o oop_file_binary_records && ./oop_file_binary_records
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
using namespace std;

class Student {
    int roll;
    char name[20];          // fixed-size array, not std::string, so the object
    float marks;            // can be written to a file as raw bytes
public:
    Student(int r = 0, const char *n = "", float m = 0) : roll(r), marks(m) {
        strncpy(name, n, sizeof(name) - 1);
        name[sizeof(name) - 1] = '\0';
    }
    int getRoll() const { return roll; }
    void show() const {
        cout << setw(5) << roll << "  " << left << setw(20) << name << right
             << setw(6) << marks << endl;
    }
};

int main() {
    const char *file = "oop_students.dat";
    Student list[] = {Student(1, "Aashish", 72.5), Student(2, "Bina", 88),
                      Student(3, "Chandra", 64.25), Student(4, "Deepa", 91)};

    ofstream out(file, ios::binary);
    for (const Student &s : list)
        out.write(reinterpret_cast<const char *>(&s), sizeof(Student));
    out.close();
    cout << "Wrote " << 4 << " records of " << sizeof(Student) << " bytes each." << endl;

    ifstream in(file, ios::binary);
    Student s;
    cout << " Roll  Name                   Marks" << endl;
    while (in.read(reinterpret_cast<char *>(&s), sizeof(Student))) s.show();
    in.close();

    int wanted = 3;
    in.open(file, ios::binary);
    bool found = false;
    while (in.read(reinterpret_cast<char *>(&s), sizeof(Student))) {
        if (s.getRoll() == wanted) {
            cout << "Found roll " << wanted << ":";
            s.show();
            found = true;
            break;
        }
    }
    if (!found) cout << "Roll " << wanted << " not found" << endl;
    return 0;
}
