// Course: CSC213 Computer Architecture
// Unit 9.1: Associative Memory - Hardware Organization, Match Logic, Read and Write
// Content addressable memory of m words x n bits: the argument register A
// is compared with every word in parallel, only in the bit positions where
// the key register K has 1s; matching words set their bit in the match
// register M. Mj = AND over i of (Aj xnor Fij) OR K'i.
// Build: g++ -Wall -std=c++17 ca_associative_memory.cpp -o ca_associative_memory && ./ca_associative_memory
#include <bitset>
#include <iostream>
#include <vector>
using namespace std;

const int n = 9;
using Word = bitset<n>;

class AssociativeMemory {
    vector<Word> words;
    vector<bool> tag;                // valid bit used by the write operation
public:
    AssociativeMemory(int m) : words(m), tag(m, false) {}

    bool write(const Word &w) {      // store into the first unused word
        for (size_t j = 0; j < words.size(); j++)
            if (!tag[j]) { words[j] = w; tag[j] = true; return true; }
        return false;
    }

    vector<bool> match(const Word &A, const Word &K) const {
        vector<bool> M(words.size());
        for (size_t j = 0; j < words.size(); j++) {
            bool x = tag[j];
            for (int i = 0; i < n; i++) {
                bool xi = (A[i] == words[j][i]);   // xnor
                x = x && (xi || !K[i]);            // unmasked bits must agree
            }
            M[j] = x;
        }
        return M;
    }

    void read(const Word &A, const Word &K) const {
        vector<bool> M = match(A, K);
        cout << "A = " << A << ", K = " << K << endl;
        for (size_t j = 0; j < words.size(); j++)
            cout << "  word " << j + 1 << ": " << words[j] << "  M = " << M[j]
                 << (M[j] ? "  <- match, read out" : "") << endl;
    }

    void erase(const Word &A, const Word &K) {     // delete matching words: clear tag bits
        vector<bool> M = match(A, K);
        for (size_t j = 0; j < words.size(); j++) if (M[j]) tag[j] = false;
    }
};

int main() {
    AssociativeMemory cam(4);
    cam.write(Word("100111100"));
    cam.write(Word("101000001"));
    cam.write(Word("101111100"));
    cam.write(Word("010110011"));

    cout << "Search on the three leftmost bits (Mano's example):" << endl;
    cam.read(Word("101111100"), Word("111000000"));

    cout << "\nSearch on the whole word:" << endl;
    cam.read(Word("101111100"), Word("111111111"));

    cout << "\nAfter deleting words whose last 2 bits are 00, then writing a new word:" << endl;
    cam.erase(Word("000000000"), Word("000000011"));
    cam.write(Word("111000111"));
    cam.read(Word("000000000"), Word("000000000"));   // K = 0 matches every valid word
    return 0;
}
