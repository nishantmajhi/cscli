// Course: CSC166 Object Oriented Programming
// Unit 3 / Unit 6: Static Data Members and Static Member Functions
// A static data member is shared by all objects (one copy per class). A
// static member function can be called without an object and can access
// only static members.
// Build: g++ -Wall -std=c++17 oop_static_members.cpp -o oop_static_members && ./oop_static_members
#include <iostream>
#include <string>
using namespace std;

class Account {
    int number;
    string owner;
    double balance;
    static int nextNumber;         // shared counter
    static double interestRate;    // same rate for every account
public:
    Account(const string &o, double b) : number(nextNumber++), owner(o), balance(b) {}
    static void setRate(double r) { interestRate = r; }   // static function
    static int totalAccounts() { return nextNumber - 1001; }
    void addInterest() { balance += balance * interestRate / 100; }
    void show() const {
        cout << "A/C " << number << "  " << owner << "  balance " << balance << endl;
    }
};

int Account::nextNumber = 1001;    // definition (and initialisation) outside the class
double Account::interestRate = 5;

int main() {
    cout << "Accounts before creating any: " << Account::totalAccounts() << endl;
    Account a("Ram", 1000), b("Sita", 2500), c("Hari", 400);
    cout << "Accounts created: " << Account::totalAccounts() << endl;

    Account::setRate(10);          // affects all accounts
    a.addInterest();
    b.addInterest();
    c.addInterest();
    a.show();
    b.show();
    c.show();
    return 0;
}
