// Course: CSC166 Object Oriented Programming
// Unit 7: Class Templates
// A generic Stack<T> class with a default size parameter, member functions
// defined outside the class template, and a template with two type
// parameters (Pair<K, V>).
// Build: g++ -Wall -std=c++17 oop_class_template.cpp -o oop_class_template && ./oop_class_template
#include <iostream>
#include <string>
using namespace std;

template <typename T, int SIZE = 10>
class Stack {
    T items[SIZE];
    int top;
public:
    Stack() : top(-1) {}
    bool push(const T &x);
    bool pop(T &x);
    bool isEmpty() const { return top == -1; }
    bool isFull() const { return top == SIZE - 1; }
};

template <typename T, int SIZE>
bool Stack<T, SIZE>::push(const T &x) {
    if (isFull()) return false;
    items[++top] = x;
    return true;
}

template <typename T, int SIZE>
bool Stack<T, SIZE>::pop(T &x) {
    if (isEmpty()) return false;
    x = items[top--];
    return true;
}

template <typename K, typename V>
class Pair {
    K key;
    V value;
public:
    Pair(const K &k, const V &v) : key(k), value(v) {}
    void show() const { cout << key << " -> " << value << endl; }
};

int main() {
    Stack<int, 3> si;                     // small int stack
    for (int i = 1; i <= 4; i++) {
        if (si.push(i * 10))
            cout << "pushed " << i * 10 << endl;
        else
            cout << "stack full, cannot push " << i * 10 << endl;
    }
    int v;
    while (si.pop(v)) cout << "popped " << v << endl;

    Stack<string> ss;                     // default SIZE = 10
    ss.push("first");
    ss.push("second");
    string s;
    while (ss.pop(s)) cout << "popped \"" << s << "\"" << endl;

    Pair<string, int> p1("age", 21);
    Pair<int, double> p2(7, 3.5);
    p1.show();
    p2.show();
    return 0;
}
