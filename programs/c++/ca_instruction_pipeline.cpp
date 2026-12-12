// Course: CSC213 Computer Architecture
// Unit 6.3: Instruction Pipeline - Four-Segment Pipeline and Pipeline Conflicts
// Simulates the four-segment pipeline FI (fetch), DA (decode + address),
// FO (fetch operand), EX (execute) on a short program. Data dependencies
// stall the dependent instruction (unless operand forwarding is on) and a
// taken branch flushes the instructions fetched after it.
// Build: g++ -Wall -std=c++17 ca_instruction_pipeline.cpp -o ca_instruction_pipeline && ./ca_instruction_pipeline
#include <iomanip>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Instr {
    string text;
    int dest;            // register written (-1 if none)
    int src1, src2;      // registers read (-1 if none)
    bool branch;         // taken branch?
};

// Returns the clock cycle at which each instruction enters each stage
void simulate(const vector<Instr> &prog, bool forwarding) {
    const char *stage[4] = {"FI", "DA", "FO", "EX"};
    int n = prog.size();
    vector<vector<int>> start(n, vector<int>(4, 0));
    int fetchFree = 1;                      // first cycle the FI segment is free
    for (int i = 0; i < n; i++) {
        int t = fetchFree;
        for (int s = 0; s < 4; s++) {
            if (i > 0) t = max(t, start[i - 1][s] + 1);    // segment busy with previous
            if (s == 2) {                                   // FO needs source operands
                for (int j = 0; j < i; j++) {
                    if (prog[j].dest < 0) continue;
                    if (prog[j].dest == prog[i].src1 || prog[j].dest == prog[i].src2) {
                        // result exists after EX of j; with forwarding it can feed EX directly
                        int ready = forwarding ? start[j][3] : start[j][3] + 1;
                        t = max(t, ready);
                    }
                }
            }
            start[i][s] = t;
            t++;
        }
        fetchFree = start[i][0] + 1;
        if (prog[i].branch) fetchFree = start[i][3] + 1;  // fetch target after branch executes
    }

    int last = start[n - 1][3];
    cout << (forwarding ? "With operand forwarding:" : "Without forwarding (stall on data dependency):") << endl;
    cout << left << setw(16) << "Instruction";
    for (int c = 1; c <= last; c++) cout << right << setw(3) << c;
    cout << endl;
    for (int i = 0; i < n; i++) {
        cout << left << setw(16) << prog[i].text;
        for (int c = 1; c <= last; c++) {
            string cell = " .";
            for (int s = 0; s < 4; s++) if (start[i][s] == c) cell = stage[s];
            // waiting between stages = stall
            for (int s = 1; s < 4; s++)
                if (c > start[i][s - 1] && c < start[i][s]) cell = "--";
            cout << right << setw(3) << cell;
        }
        cout << endl;
    }
    cout << "Total cycles: " << last << " (ideal without conflicts: " << n + 3 << ")\n" << endl;
}

int main() {
    // registers R1..R5 as 1..5
    vector<Instr> prog = {
        {"LOAD R1, A", 1, -1, -1, false},
        {"LOAD R2, B", 2, -1, -1, false},
        {"ADD R3, R1, R2", 3, 1, 2, false},   // depends on R2 (data hazard)
        {"SUB R4, R3, R1", 4, 3, 1, false},   // depends on R3
        {"BRZ L1", -1, 4, -1, true},          // branch taken: pipeline must wait
        {"L1: STORE R4, X", -1, 4, -1, false},
        {"INC R5", 5, 5, -1, false},
    };
    simulate(prog, false);
    simulate(prog, true);
    cout << "Legend: FI fetch, DA decode/address, FO fetch operand, EX execute, -- stall" << endl;
    return 0;
}
