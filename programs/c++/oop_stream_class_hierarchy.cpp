// Course: CSC166 Object Oriented Programming
// Unit 8: File Handling - Stream Class Hierarchy and Unformatted I/O
// cin/cout/cerr/clog are objects of istream/ostream (derived from ios).
// Unformatted functions: get(), put(), getline(), read(), write(),
// gcount(), ignore(), peek(), putback().
// Build: g++ -Wall -std=c++17 oop_stream_class_hierarchy.cpp -o oop_stream_class_hierarchy && ./oop_stream_class_hierarchy
// Input: a line of text, then a word, then another line.
//
//            ios_base
//               |
//              ios
//          /         \   .
//      istream     ostream
//     /     \       /    \   .
// ifstream  iostream    ofstream
//               |
//            fstream
#include <iostream>
using namespace std;

int main() {
    char line[80];
    cout << "Enter a line of text: ";
    cin.getline(line, 80);                // reads spaces too, stops at newline
    cout << "getline read " << cin.gcount() - 1 << " characters: ";
    cout.write(line, 5);                  // write first 5 characters only
    cout << "... (first 5 shown with write())" << endl;

    cout << "Enter a word: ";
    char c;
    int vowels = 0;
    while (cin.get(c) && c != '\n') {     // get() reads one char, including spaces
        cout.put(c >= 'a' && c <= 'z' ? c - 32 : c);   // put() writes one char
        if (c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u') vowels++;
    }
    cout << "  <- uppercased with put(); vowels = " << vowels << endl;

    cout << "Enter another line: ";
    char first = cin.peek();              // look without extracting
    cout << "peek() sees '" << first << "'" << endl;
    cin.ignore(3);                        // skip 3 characters
    char rest[80];
    cin.getline(rest, 80);
    cout << "after ignore(3): \"" << rest << "\"" << endl;

    cerr << "cerr: unbuffered error stream" << endl;
    clog << "clog: buffered log stream" << endl;
    return 0;
}
