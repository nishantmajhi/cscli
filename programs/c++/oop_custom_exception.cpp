// Course: CSC166 Object Oriented Programming
// Unit 7: Exception Handling - User-Defined Exception Classes
// Exception classes derived from std::exception carry extra information.
// A bank account throws InsufficientFunds / InvalidAmount; catch blocks
// are ordered from most derived to most general.
// Build: g++ -Wall -std=c++17 oop_custom_exception.cpp -o oop_custom_exception && ./oop_custom_exception
#include <exception>
#include <iostream>
#include <string>
using namespace std;

class BankError : public exception {
protected:
    string message;
public:
    BankError(const string &m) : message(m) {}
    const char *what() const noexcept override { return message.c_str(); }
};

class InvalidAmount : public BankError {
public:
    InvalidAmount(double amt) : BankError("invalid amount: " + to_string(amt)) {}
};

class InsufficientFunds : public BankError {
    double shortBy;
public:
    InsufficientFunds(double s) : BankError("insufficient funds"), shortBy(s) {}
    double shortage() const { return shortBy; }
};

class Account {
    double balance;
public:
    Account(double b) : balance(b) {}
    void withdraw(double amt) {
        if (amt <= 0) throw InvalidAmount(amt);
        if (amt > balance) throw InsufficientFunds(amt - balance);
        balance -= amt;
        cout << "Withdrew " << amt << ", balance now " << balance << endl;
    }
};

int main() {
    Account acc(1000);
    double requests[] = {300, -50, 1200, 700};
    for (double r : requests) {
        try {
            acc.withdraw(r);
        } catch (const InsufficientFunds &e) {      // most specific first
            cout << "Error: " << e.what() << " (short by " << e.shortage() << ")" << endl;
        } catch (const BankError &e) {
            cout << "Error: " << e.what() << endl;
        }
    }
    return 0;
}
