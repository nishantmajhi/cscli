// Course: CSC213 Computer Architecture
// Unit 5.2: Instruction Formats - Three, Two, One and Zero Address Instructions
// Evaluates X = (A + B) * (C + D) with programs written for each format and
// executes them on tiny simulated machines (general registers, accumulator,
// and a stack machine using RPN), counting instructions.
// Build: g++ -Wall -std=c++17 ca_instruction_formats.cpp -o ca_instruction_formats && ./ca_instruction_formats
#include <iostream>
#include <map>
#include <stack>
#include <string>
using namespace std;

map<string, int> mem = {{"A", 2}, {"B", 3}, {"C", 4}, {"D", 5}, {"X", 0}};
map<string, int> reg;   // R1, R2 or AC

int val(const string &x) { return reg.count(x) ? reg[x] : mem[x]; }
void store(const string &x, int v) { if (x[0] == 'R' || x == "AC") reg[x] = v; else mem[x] = v; }

int main() {
    cout << "X = (A + B) * (C + D) with A=2, B=3, C=4, D=5\n" << endl;

    cout << "Three-address instructions:" << endl;
    struct I3 { string op, d, s1, s2; } p3[] = {
        {"ADD", "R1", "A", "B"}, {"ADD", "R2", "C", "D"}, {"MUL", "X", "R1", "R2"}};
    for (auto &i : p3) {
        int r = i.op == "ADD" ? val(i.s1) + val(i.s2) : val(i.s1) * val(i.s2);
        store(i.d, r);
        cout << "  " << i.op << " " << i.d << ", " << i.s1 << ", " << i.s2 << "\t; " << i.d << " <- " << r << endl;
    }
    cout << "  X = " << mem["X"] << " (3 instructions)\n" << endl;

    mem["X"] = 0; reg.clear();
    cout << "Two-address instructions:" << endl;
    struct I2 { string op, d, s; } p2[] = {
        {"MOV", "R1", "A"}, {"ADD", "R1", "B"}, {"MOV", "R2", "C"},
        {"ADD", "R2", "D"}, {"MUL", "R1", "R2"}, {"MOV", "X", "R1"}};
    for (auto &i : p2) {
        int r = i.op == "MOV" ? val(i.s) : i.op == "ADD" ? val(i.d) + val(i.s) : val(i.d) * val(i.s);
        store(i.d, r);
        cout << "  " << i.op << " " << i.d << ", " << i.s << "\t; " << i.d << " <- " << r << endl;
    }
    cout << "  X = " << mem["X"] << " (6 instructions)\n" << endl;

    mem["X"] = 0; reg.clear(); mem["T"] = 0;
    cout << "One-address (accumulator) instructions:" << endl;
    struct I1 { string op, a; } p1[] = {
        {"LOAD", "A"}, {"ADD", "B"}, {"STORE", "T"}, {"LOAD", "C"},
        {"ADD", "D"}, {"MUL", "T"}, {"STORE", "X"}};
    int AC = 0;
    for (auto &i : p1) {
        if (i.op == "LOAD") AC = mem[i.a];
        else if (i.op == "ADD") AC += mem[i.a];
        else if (i.op == "MUL") AC *= mem[i.a];
        else mem[i.a] = AC;
        cout << "  " << i.op << " " << i.a << "\t; AC = " << AC << endl;
    }
    cout << "  X = " << mem["X"] << " (7 instructions)\n" << endl;

    mem["X"] = 0;
    cout << "Zero-address (stack) instructions, RPN: A B + C D + *" << endl;
    struct I0 { string op, a; } p0[] = {
        {"PUSH", "A"}, {"PUSH", "B"}, {"ADD", ""}, {"PUSH", "C"},
        {"PUSH", "D"}, {"ADD", ""}, {"MUL", ""}, {"POP", "X"}};
    stack<int> st;
    for (auto &i : p0) {
        if (i.op == "PUSH") st.push(mem[i.a]);
        else if (i.op == "POP") { mem[i.a] = st.top(); st.pop(); }
        else {
            int b = st.top(); st.pop();
            int a = st.top(); st.pop();
            st.push(i.op == "ADD" ? a + b : a * b);
        }
        cout << "  " << i.op << " " << i.a << "\t; top of stack = " << (st.empty() ? 0 : st.top()) << endl;
    }
    cout << "  X = " << mem["X"] << " (8 instructions)" << endl;
    return 0;
}
