// Course: CSC166 Object Oriented Programming
// Unit 8: File Handling - Copying a File Character by Character
// Uses an fstream opened in both input and output modes to create a source
// file, then copies it to another file with get()/put() converting to
// upper case. Creates "oop_source.txt" and "oop_copy.txt".
// Build: g++ -Wall -std=c++17 oop_file_copy.cpp -o oop_file_copy && ./oop_file_copy
#include <cctype>
#include <fstream>
#include <iostream>
using namespace std;

int main() {
    fstream src("oop_source.txt", ios::out | ios::in | ios::trunc);
    if (!src) {
        cerr << "Cannot create oop_source.txt" << endl;
        return 1;
    }
    src << "Streams make file copying easy.\nThis is line two.\n";
    src.seekg(0);                         // rewind to read what we wrote

    ofstream dst("oop_copy.txt");
    char ch;
    int count = 0;
    while (src.get(ch)) {
        dst.put(static_cast<char>(toupper(static_cast<unsigned char>(ch))));
        count++;
    }
    src.close();
    dst.close();
    cout << "Copied " << count << " characters." << endl;

    ifstream check("oop_copy.txt");
    cout << "oop_copy.txt contains:" << endl << check.rdbuf();   // dump whole file
    return 0;
}
