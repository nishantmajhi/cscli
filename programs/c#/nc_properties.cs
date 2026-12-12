// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Properties
// Full properties with a backing field and validation, auto-implemented
// properties, read-only and computed properties, private setters,
// expression-bodied members and static properties.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class BankAccount
{
    private decimal balance;                     // backing field

    public string Owner { get; set; }            // auto-implemented property
    public string AccountNo { get; private set; } // readable everywhere, set only inside
    public DateTime Opened { get; } = DateTime.Today; // get-only auto property with initializer
    public static decimal MinimumBalance { get; set; } = 500m;

    public decimal Balance                       // full property with validation
    {
        get { return balance; }
        private set
        {
            if (value < 0) throw new ArgumentException("Balance cannot be negative");
            balance = value;
        }
    }

    public bool CanWithdraw => Balance > MinimumBalance;  // computed, expression-bodied

    public BankAccount(string owner, string no, decimal initial)
    {
        Owner = owner;
        AccountNo = no;
        Balance = initial;
    }

    public void Deposit(decimal amount) => Balance += amount;

    public bool Withdraw(decimal amount)
    {
        if (Balance - amount < MinimumBalance) return false;
        Balance -= amount;
        return true;
    }
}

class Properties
{
    static void Main()
    {
        var acc = new BankAccount("Sita", "ACC-1001", 1000m);
        Console.WriteLine("Owner={0} No={1} Balance={2} Opened={3:yyyy-MM-dd}",
                          acc.Owner, acc.AccountNo, acc.Balance, acc.Opened);
        acc.Deposit(250m);
        Console.WriteLine("After deposit 250  : " + acc.Balance);
        Console.WriteLine("Withdraw 600       : " + acc.Withdraw(600m) + " -> " + acc.Balance);
        Console.WriteLine("Withdraw 600 again : " + acc.Withdraw(600m) + " -> " + acc.Balance);
        Console.WriteLine("CanWithdraw        : " + acc.CanWithdraw);
        acc.Owner = "Sita Sharma";                 // public setter
        // acc.AccountNo = "X";                    // compile error: setter is private
        Console.WriteLine("Owner changed to   : " + acc.Owner);
        Console.WriteLine("MinimumBalance     : " + BankAccount.MinimumBalance);
    }
}
