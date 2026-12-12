// Course: CSC213 Computer Architecture
// Unit 9.1: Cache Memory - Set-Associative Mapping
// A cache of 8 lines organised as 4 sets x 2 ways (2-way set associative)
// with LRU replacement inside each set. The block number gives
// set = block mod 4 and tag = block / 4. Compares hit ratios of direct
// (1-way), 2-way, 4-way and fully associative (8-way) caches of equal size.
// Build: g++ -Wall -std=c++17 ca_cache_set_associative.cpp -o ca_cache_set_associative && ./ca_cache_set_associative
#include <iomanip>
#include <iostream>
#include <vector>
using namespace std;

int simulate(const vector<int> &blocks, int totalLines, int ways, bool trace) {
    int sets = totalLines / ways;
    vector<vector<int>> tag(sets, vector<int>(ways, -1)), used(sets, vector<int>(ways, 0));
    int hits = 0, t = 0;
    if (trace) cout << "Block  Set  Tag  Result" << endl;
    for (int b : blocks) {
        t++;
        int s = b % sets, tg = b / sets;
        int way = -1;
        for (int w = 0; w < ways; w++) if (tag[s][w] == tg) way = w;
        bool hit = way >= 0;
        if (hit) hits++;
        else {                                   // LRU victim within the set
            way = 0;
            for (int w = 0; w < ways; w++) {
                if (tag[s][w] == -1) { way = w; break; }
                if (used[s][w] < used[s][way]) way = w;
            }
            tag[s][way] = tg;
        }
        used[s][way] = t;
        if (trace) cout << setw(5) << b << setw(5) << s << setw(5) << tg << "  " << (hit ? "HIT" : "MISS") << endl;
    }
    return hits;
}

int main() {
    // Blocks 0, 4, 8 all map to set 0 in a 4-set cache: conflicts for direct mapping
    vector<int> refs = {0, 4, 0, 8, 0, 4, 1, 5, 1, 9, 0, 4, 8, 0, 12, 0};
    cout << "2-way set-associative cache, 8 lines = 4 sets x 2 ways:" << endl;
    int h = simulate(refs, 8, 2, true);
    cout << "Hits = " << h << " / " << refs.size() << endl << endl;

    cout << "Same reference string, same cache size, different associativity:" << endl;
    for (int ways : {1, 2, 4, 8}) {
        int hits = simulate(refs, 8, ways, false);
        cout << "  " << ways << "-way (" << 8 / ways << " sets): hit ratio = " << fixed
             << setprecision(3) << (double)hits / refs.size()
             << (ways == 1 ? "  (direct mapping)" : ways == 8 ? "  (fully associative)" : "") << endl;
    }
    return 0;
}
