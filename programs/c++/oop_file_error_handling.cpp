// Course: CSC166 Object Oriented Programming
// Unit 8: Testing Errors during File Operations
// Uses the stream state functions good(), eof(), fail(), bad(), clear()
// and rdstate(), and optionally makes a stream throw exceptions.
// Creates "oop_numbers.txt".
// Build: g++ -Wall -std=c++17 oop_file_error_handling.cpp -o oop_file_error_handling && ./oop_file_error_handling
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

void report(const ios &s, const char *label) {
    cout << label << ": good=" << s.good() << " eof=" << s.eof()
         << " fail=" << s.fail() << " bad=" << s.bad() << endl;
}

int main() {
    ifstream missing("no_such_file_123.txt");
    if (!missing) cout << "Opening a missing file failed (as expected)" << endl;
    report(missing, "missing file  ");

    ofstream out("oop_numbers.txt");
    out << "10 20 abc 30";
    out.close();

    ifstream in("oop_numbers.txt");
    int n, sum = 0;
    while (true) {
        in >> n;
        if (in.eof()) break;
        if (in.fail()) {                 // "abc" is not an int
            report(in, "after bad data");
            in.clear();                  // reset the error flags
            string junk;
            in >> junk;                  // skip the bad token
            cout << "skipped \"" << junk << "\"" << endl;
            continue;
        }
        sum += n;
    }
    // the last value is read and eof is set at the same time
    if (!in.fail()) sum += n;
    report(in, "at end of file ");
    cout << "Sum of valid numbers = " << sum << endl;

    ifstream ex;
    ex.exceptions(ifstream::failbit | ifstream::badbit);   // throw instead of flags
    try {
        ex.open("still_missing_456.txt");
    } catch (const ios_base::failure &e) {
        cout << "Exception while opening file: caught ios_base::failure" << endl;
    }
    return 0;
}
