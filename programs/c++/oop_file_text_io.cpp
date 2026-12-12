// Course: CSC166 Object Oriented Programming
// Unit 8: File Input/Output with Streams - Opening, Closing, Read/Write Text Files
// Writes lines to a text file with ofstream, appends with ios::app, reads it
// back line by line and word by word with ifstream, and counts characters,
// words and lines. Creates "oop_notes.txt" in the current directory.
// Build: g++ -Wall -std=c++17 oop_file_text_io.cpp -o oop_file_text_io && ./oop_file_text_io
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

int main() {
    const char *filename = "oop_notes.txt";

    ofstream out(filename);              // open for writing (truncates)
    if (!out) {
        cerr << "Cannot open " << filename << " for writing" << endl;
        return 1;
    }
    out << "Object oriented programming" << endl;
    out << "uses classes and objects" << endl;
    out.close();                         // close explicitly

    out.open(filename, ios::app);        // reopen in append mode
    out << "C++ supports it well" << endl;
    out.close();

    ifstream in(filename);               // open for reading
    string line;
    int lineNo = 0;
    cout << "Contents of " << filename << ":" << endl;
    while (getline(in, line))            // loop ends at end of file
        cout << "  " << ++lineNo << ": " << line << endl;
    in.close();

    in.open(filename);
    string word;
    int words = 0;
    while (in >> word) words++;          // >> skips whitespace
    in.close();

    in.open(filename);
    char ch;
    int chars = 0;
    while (in.get(ch)) chars++;
    in.close();

    cout << "Lines: " << lineNo << ", Words: " << words << ", Characters: " << chars << endl;
    return 0;
}
