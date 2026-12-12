// Course: CSC213 Computer Architecture
// Unit 5.1-5.2: CPU Organization - Register Stack and Subroutine Call/Return
// A 64-word register stack with SP, FULL and EMTY flags exactly as in Mano
// (push: SP <- SP + 1, M[SP] <- DR; pop: DR <- M[SP], SP <- SP - 1), used
// to evaluate a reverse Polish expression and to save return addresses for
// nested subroutine calls.
// Build: g++ -Wall -std=c++17 ca_stack_organization.cpp -o ca_stack_organization && ./ca_stack_organization
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

class RegisterStack {
    int M[64];
    int SP = 0;              // 6-bit stack pointer
    bool FULL = false, EMTY = true;
public:
    bool push(int DR) {
        if (FULL) { cout << "  stack overflow" << endl; return false; }
        SP = (SP + 1) % 64;
        M[SP] = DR;
        if (SP == 0) FULL = true;
        EMTY = false;
        return true;
    }
    bool pop(int &DR) {
        if (EMTY) { cout << "  stack underflow" << endl; return false; }
        DR = M[SP];
        SP = (SP + 63) % 64;
        if (SP == 0) EMTY = true;
        FULL = false;
        return true;
    }
    int sp() const { return SP; }
};

int evaluateRPN(const string &expr) {
    RegisterStack s;
    istringstream in(expr);
    string tok;
    while (in >> tok) {
        if (tok == "+" || tok == "-" || tok == "*" || tok == "/") {
            int b, a;
            s.pop(b);
            s.pop(a);
            int r = tok == "+" ? a + b : tok == "-" ? a - b : tok == "*" ? a * b : a / b;
            s.push(r);
            cout << "  " << a << " " << tok << " " << b << " = " << r << "  (SP = " << s.sp() << ")" << endl;
        } else {
            s.push(stoi(tok));
            cout << "  push " << tok << "  (SP = " << s.sp() << ")" << endl;
        }
    }
    int result;
    s.pop(result);
    return result;
}

RegisterStack callStack;
int PC;

void call(int target, int returnAddr) {
    callStack.push(returnAddr);           // SP <- SP + 1, M[SP] <- PC
    cout << "  CALL " << target << " (return address " << returnAddr << " pushed)" << endl;
    PC = target;
}
void ret() {
    callStack.pop(PC);                    // PC <- M[SP], SP <- SP - 1
    cout << "  RET  to " << PC << endl;
}

int main() {
    string expr = "3 4 * 5 6 * +";        // (3 * 4) + (5 * 6)
    cout << "Evaluating RPN \"" << expr << "\":" << endl;
    int result = evaluateRPN(expr);
    cout << "Result = " << result << endl;

    cout << "\nNested subroutine calls:" << endl;
    PC = 100;
    call(500, 101);    // main calls SUB1
    call(800, 503);    // SUB1 calls SUB2
    ret();             // back into SUB1
    ret();             // back into main
    int dummy;
    callStack.pop(dummy);  // one pop too many
    return 0;
}
