// Course: CSC213 Computer Architecture
// Unit 6.4: Vector Processing - Vector Operations and Matrix Multiplication
// Compares scalar loop execution with vector instructions (C(1:n) = A + B),
// and computes a matrix product as inner products, estimating the time on a
// pipelined multiply-add unit: each inner product of length n needs about
// n + (pipeline depth) cycles instead of n * (depth) cycles.
// Build: g++ -Wall -std=c++17 ca_vector_processing.cpp -o ca_vector_processing && ./ca_vector_processing
#include <iomanip>
#include <iostream>
#include <vector>
using namespace std;

using Vec = vector<double>;

// A "vector instruction": one operation applied to all elements
Vec vadd(const Vec &a, const Vec &b) { Vec c(a.size()); for (size_t i = 0; i < a.size(); i++) c[i] = a[i] + b[i]; return c; }
Vec vmul(const Vec &a, const Vec &b) { Vec c(a.size()); for (size_t i = 0; i < a.size(); i++) c[i] = a[i] * b[i]; return c; }
double vdot(const Vec &a, const Vec &b) { double s = 0; for (size_t i = 0; i < a.size(); i++) s += a[i] * b[i]; return s; }

void print(const char *name, const Vec &v) {
    cout << name << " = [";
    for (size_t i = 0; i < v.size(); i++) cout << (i ? " " : "") << v[i];
    cout << "]" << endl;
}

int main() {
    Vec A = {1, 2, 3, 4, 5, 6, 7, 8}, B = {8, 7, 6, 5, 4, 3, 2, 1};
    print("A", A);
    print("B", B);
    print("C = A + B (vector add)", vadd(A, B));
    print("C = A * B (vector multiply)", vmul(A, B));
    cout << "A . B (inner product) = " << vdot(A, B) << endl;

    cout << "\nScalar program:  DO 20 I = 1, 100 / 20 C(I) = B(I) + A(I)" << endl;
    cout << "  -> 100 iterations of: fetch operands, add, store, increment, test, branch" << endl;
    cout << "Vector instruction: C(1:100) = A(1:100) + B(1:100)" << endl;
    cout << "  -> one instruction: opcode, base addresses of A, B, C, and length 100" << endl;

    int n = 3;
    vector<Vec> X = {{1, 2, 3}, {4, 5, 6}, {7, 8, 9}}, Y = {{9, 8, 7}, {6, 5, 4}, {3, 2, 1}};
    cout << "\nMatrix multiplication Z = X * Y as n*n inner products:" << endl;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            Vec col(n);
            for (int k = 0; k < n; k++) col[k] = Y[k][j];
            cout << setw(6) << vdot(X[i], col);
        }
        cout << endl;
    }

    int depth = 4;                // stages in the floating-point adder/multiplier
    for (int size : {3, 100}) {
        long scalar = (long)size * size * size * depth;               // no overlap
        long pipelined = (long)size * size * (size + depth - 1);     // overlapped inner products
        cout << "n = " << setw(3) << size << ": scalar ~" << setw(9) << scalar << " cycles, pipelined ~"
             << setw(8) << pipelined << " cycles, speedup " << fixed << setprecision(2)
             << (double)scalar / pipelined << endl;
        cout.unsetf(ios::fixed);
    }
    return 0;
}
