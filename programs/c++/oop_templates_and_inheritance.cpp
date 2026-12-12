// Course: CSC166 Object Oriented Programming
// Unit 7: Templates and Inheritance
// A class template derived from another class template, a non-template
// class derived from a template instantiation, and a template derived
// from an ordinary class.
// Build: g++ -Wall -std=c++17 oop_templates_and_inheritance.cpp -o oop_templates_and_inheritance && ./oop_templates_and_inheritance
#include <iostream>
#include <string>
using namespace std;

template <typename T>
class Container {
protected:
    T items[20];
    int count = 0;
public:
    void add(const T &x) { if (count < 20) items[count++] = x; }
    int size() const { return count; }
    void show() const {
        for (int i = 0; i < count; i++) cout << items[i] << " ";
        cout << endl;
    }
};

template <typename T>
class SortedContainer : public Container<T> {     // template from template
public:
    void add(const T &x) {
        // members of a dependent base must be reached via this->
        int i = this->count - 1;
        while (i >= 0 && this->items[i] > x) {
            this->items[i + 1] = this->items[i];
            i--;
        }
        this->items[i + 1] = x;
        this->count++;
    }
    T smallest() const { return this->items[0]; }
};

class IntBag : public Container<int> {           // ordinary class from instantiation
public:
    int total() const {
        int s = 0;
        for (int i = 0; i < count; i++) s += items[i];
        return s;
    }
};

class Named {
protected:
    string name;
public:
    Named(const string &n) : name(n) {}
};

template <typename T>
class NamedValue : public Named {                // template from ordinary class
    T value;
public:
    NamedValue(const string &n, const T &v) : Named(n), value(v) {}
    void show() const { cout << name << " = " << value << endl; }
};

int main() {
    SortedContainer<int> sc;
    for (int x : {42, 7, 19, 3, 25}) sc.add(x);
    cout << "SortedContainer<int>   : "; sc.show();
    cout << "smallest = " << sc.smallest() << endl;

    SortedContainer<string> names;
    for (const char *n : {"Mina", "Arun", "Ziya", "Kiran"}) names.add(n);
    cout << "SortedContainer<string>: "; names.show();

    IntBag bag;
    bag.add(5); bag.add(10); bag.add(15);
    cout << "IntBag total = " << bag.total() << endl;

    NamedValue<double> nv("gravity", 9.81);
    NamedValue<char> grade("grade", 'A');
    nv.show();
    grade.show();
    return 0;
}
