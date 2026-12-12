// Course: CSC213 Computer Architecture
// Unit 6.2: Pipelining - Space-Time Diagram and Speedup Equation
// Draws the space-time diagram of a k-segment pipeline processing n tasks,
// and computes non-pipelined time n*tn, pipelined time (k + n - 1)*tp,
// speedup S = n*tn / ((k + n - 1)*tp), efficiency and throughput.
// Also simulates the Ai*Bi + Ci example with registers R1..R5.
// Build: g++ -Wall -std=c++17 ca_pipeline_simulation.cpp -o ca_pipeline_simulation && ./ca_pipeline_simulation
#include <iomanip>
#include <iostream>
using namespace std;

void spaceTime(int k, int n) {
    int cycles = k + n - 1;
    cout << "Space-time diagram, k = " << k << " segments, n = " << n << " tasks" << endl;
    cout << "Clock:    ";
    for (int c = 1; c <= cycles; c++) cout << setw(4) << c;
    cout << endl;
    for (int s = 1; s <= k; s++) {
        cout << "Segment " << s << ":";
        for (int c = 1; c <= cycles; c++) {
            int task = c - s + 1;          // task in segment s at clock c
            if (task >= 1 && task <= n) cout << setw(3) << "T" << task;
            else cout << setw(4) << "-";
        }
        cout << endl;
    }
}

void speedup(int k, int n, double tp) {
    double tn = k * tp;                    // non-pipelined unit takes all k steps
    double nonPipe = n * tn;
    double pipe = (k + n - 1) * tp;
    double S = nonPipe / pipe;
    cout << fixed << setprecision(2);
    cout << "k=" << k << ", n=" << setw(5) << n << ", tp=" << tp << " ns: non-pipelined "
         << setw(9) << nonPipe << " ns, pipelined " << setw(8) << pipe << " ns, speedup "
         << S << ", efficiency " << S / k * 100 << "%" << endl;
}

int main() {
    spaceTime(4, 6);
    cout << endl;
    cout << "Speedup approaches k as n grows:" << endl;
    for (int n : {1, 10, 100, 1000, 10000}) speedup(4, n, 20);
    cout.unsetf(ios::fixed);

    // Ai * Bi + Ci, 3 segments: (R1<-Ai, R2<-Bi) | (R3<-R1*R2, R4<-Ci) | (R5<-R3+R4)
    int A[] = {1, 2, 3, 4, 5, 6, 7}, B[] = {3, 3, 3, 3, 3, 3, 3}, C[] = {10, 20, 30, 40, 50, 60, 70};
    int n = 7;
    int R1 = 0, R2 = 0, R3 = 0, R4 = 0, R5 = 0;
    bool v1 = false, v2 = false, v3 = false;   // valid bits for each stage's registers
    cout << "\nPipeline for Ai*Bi + Ci:" << endl;
    cout << "Clock  R1  R2   R3  R4   R5" << endl;
    for (int clk = 1; clk <= n + 2; clk++) {
        // all registers load on the same clock edge, so compute from the last stage back
        if (v2) { R5 = R3 + R4; v3 = true; } else v3 = false;
        if (v1) { R3 = R1 * R2; R4 = C[clk - 3 + 1]; v2 = true; } else v2 = false;
        if (clk <= n) { R1 = A[clk - 1]; R2 = B[clk - 1]; v1 = true; } else v1 = false;
        cout << setw(4) << clk << "  " << setw(3) << (v1 ? to_string(R1) : "-") << setw(4) << (v1 ? to_string(R2) : "-")
             << setw(5) << (v2 ? to_string(R3) : "-") << setw(4) << (v2 ? to_string(R4) : "-")
             << setw(5) << (v3 ? to_string(R5) : "-") << endl;
    }
    return 0;
}
