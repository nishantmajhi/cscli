// Course: CSC213 Computer Architecture
// Unit 9.1: Cache Memory - Fully Associative Mapping with FIFO and LRU Replacement
// Any block may be placed in any of the 4 cache lines; the whole block
// number is the tag and all tags are searched (associatively). When the
// cache is full the victim is chosen by FIFO or by least recently used.
// Build: g++ -Wall -std=c++17 ca_cache_associative_mapping.cpp -o ca_cache_associative_mapping && ./ca_cache_associative_mapping
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

void simulate(const vector<int> &blocks, int lines, bool lru) {
    vector<int> tag(lines, -1);
    vector<int> stamp(lines, 0);       // time loaded (FIFO) or last used (LRU)
    int hits = 0, t = 0;
    cout << (lru ? "LRU" : "FIFO") << " replacement, " << lines << " lines" << endl;
    cout << "Block  Result  Cache contents" << endl;
    for (int b : blocks) {
        t++;
        int found = -1;
        for (int i = 0; i < lines; i++) if (tag[i] == b) found = i;   // parallel tag compare
        string result;
        if (found >= 0) {
            hits++;
            result = "HIT ";
            if (lru) stamp[found] = t;
        } else {
            int victim = 0;
            for (int i = 0; i < lines; i++) {
                if (tag[i] == -1) { victim = i; break; }             // free line first
                if (stamp[i] < stamp[victim]) victim = i;
            }
            tag[victim] = b;
            stamp[victim] = t;
            result = "MISS";
        }
        cout << setw(5) << b << "  " << result << "   ";
        for (int x : tag) cout << setw(3) << (x < 0 ? string("-") : to_string(x));
        cout << endl;
    }
    cout << "Hits = " << hits << " / " << blocks.size() << ", hit ratio = "
         << fixed << setprecision(3) << (double)hits / blocks.size() << "\n" << endl;
    cout.unsetf(ios::fixed);
}

int main() {
    vector<int> refs = {1, 2, 3, 4, 1, 2, 5, 1, 2, 3, 4, 5};   // block numbers
    simulate(refs, 4, false);
    simulate(refs, 4, true);
    return 0;
}
