// Course: CSC213 Computer Architecture
// Unit 6.1: Parallel Processing - Flynn's Classification and Multiple Functional Units
// Simulates SISD (one instruction on one datum per step), SIMD (one
// instruction on many data in lock step), MISD (several instructions on
// the same data stream) and MIMD (independent instruction streams on
// independent data), counting the steps each needs.
// Build: g++ -Wall -std=c++17 ca_flynn_classification.cpp -o ca_flynn_classification && ./ca_flynn_classification
#include <functional>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main() {
    vector<int> data = {3, 1, 4, 1, 5, 9, 2, 6};
    auto square = [](int x) { return x * x; };

    // SISD: one processing element, one element per step
    vector<int> sisd;
    int steps = 0;
    for (int x : data) { sisd.push_back(square(x)); steps++; }
    cout << "SISD : squares computed one by one in " << steps << " steps" << endl;

    // SIMD: P processing elements execute the same instruction together
    int P = 4;
    vector<int> simd(data.size());
    steps = 0;
    for (size_t base = 0; base < data.size(); base += P) {
        for (int pe = 0; pe < P && base + pe < data.size(); pe++)   // "simultaneously"
            simd[base + pe] = square(data[base + pe]);
        steps++;
    }
    cout << "SIMD : " << P << " PEs in lock step, same result in " << steps << " steps:";
    for (int v : simd) cout << " " << v;
    cout << endl;

    // MISD: different instructions applied to the same data item (e.g. fault tolerance)
    vector<pair<string, function<int(int)>>> units = {
        {"x*x", square}, {"x+x", [](int x) { return x + x; }}, {"x-1", [](int x) { return x - 1; }}};
    cout << "MISD : data item 7 through " << units.size() << " different units:";
    for (auto &u : units) cout << "  " << u.first << "=" << u.second(7);
    cout << endl;

    // MIMD: each processor runs its own program on its own data
    int sum = 0, product = 1, maxVal = data[0];
    for (int x : data) sum += x;                        // processor 1
    for (int i = 0; i < 4; i++) product *= data[i];     // processor 2
    for (int x : data) maxVal = max(maxVal, x);         // processor 3
    cout << "MIMD : P1 sum = " << sum << ", P2 product of first four = " << product
         << ", P3 max = " << maxVal << " (independent streams)" << endl;
    return 0;
}
