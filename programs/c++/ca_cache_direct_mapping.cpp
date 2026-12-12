// Course: CSC213 Computer Architecture
// Unit 9.1: Cache Memory - Direct Mapping, Hit and Miss Ratio, Write Policies
// A direct-mapped cache of 8 lines with 4-word blocks. Each address splits
// into tag | index | word; the line at "index" holds one block. Reports
// hits/misses for a reference string and counts memory writes under
// write-through versus write-back.
// Build: g++ -Wall -std=c++17 ca_cache_direct_mapping.cpp -o ca_cache_direct_mapping && ./ca_cache_direct_mapping
#include <iomanip>
#include <iostream>
#include <vector>
using namespace std;

const int LINES = 8, BLOCK = 4;

struct Line { bool valid = false, dirty = false; int tag = 0; };

int main() {
    // (address, isWrite) pairs: a loop over a small array with some conflicts
    vector<pair<int, bool>> refs = {{0, false}, {1, false}, {2, true}, {3, false}, {32, false},
                                    {33, true}, {0, false}, {4, false}, {5, false}, {36, true},
                                    {4, false}, {64, false}, {0, false}, {2, false}, {100, true}};
    vector<Line> cache(LINES);
    int hits = 0, misses = 0, wtWrites = 0, wbWrites = 0;

    cout << "Address  Tag Index Word  Result" << endl;
    for (auto &r : refs) {
        int addr = r.first;
        int word = addr % BLOCK;
        int blockNo = addr / BLOCK;
        int index = blockNo % LINES;        // which line the block must go to
        int tag = blockNo / LINES;
        Line &L = cache[index];
        bool hit = L.valid && L.tag == tag;
        cout << setw(7) << addr << setw(5) << tag << setw(6) << index << setw(5) << word << "  "
             << (hit ? "HIT " : "MISS") << (r.second ? " (write)" : "");
        if (!hit) {
            misses++;
            if (L.valid && L.dirty) { wbWrites++; cout << "  [write back dirty block]"; }
            if (L.valid) cout << "  [replaces tag " << L.tag << "]";
            L.valid = true;
            L.tag = tag;
            L.dirty = false;
        } else
            hits++;
        if (r.second) {
            wtWrites++;                     // write-through: every write goes to memory
            L.dirty = true;                 // write-back: mark and write later
        }
        cout << endl;
    }
    for (Line &L : cache) if (L.valid && L.dirty) wbWrites++;   // flush at the end

    int total = hits + misses;
    cout << "\nHits = " << hits << ", Misses = " << misses << ", Hit ratio = "
         << fixed << setprecision(3) << (double)hits / total << endl;
    cout << "Memory writes: write-through = " << wtWrites << ", write-back = " << wbWrites << endl;
    double tc = 10, tm = 100;               // access times in ns
    cout << "Average access time (tc=10ns, tm=100ns) = h*tc + (1-h)*(tc+tm) = "
         << (double)hits / total * tc + (double)misses / total * (tc + tm) << " ns" << endl;
    return 0;
}
