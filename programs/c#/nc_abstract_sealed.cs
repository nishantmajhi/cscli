// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - abstract class, sealed class
// An abstract class cannot be instantiated and may contain abstract members
// that derived classes must implement; a sealed class cannot be inherited.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

abstract class Payment
{
    public decimal Amount { get; private set; }
    protected Payment(decimal amount) { Amount = amount; }

    public abstract decimal Fee();               // must be implemented

    public void Process()                        // concrete template method
    {
        Console.WriteLine("{0,-14} amount {1,8} fee {2,6} total {3,8}",
                          GetType().Name, Amount, Fee(), Amount + Fee());
    }
}

class CardPayment : Payment
{
    public CardPayment(decimal amount) : base(amount) { }
    public override decimal Fee() { return Math.Round(Amount * 0.02m, 2); }
}

sealed class WalletPayment : Payment             // no class can derive from this
{
    public WalletPayment(decimal amount) : base(amount) { }
    public override decimal Fee() { return 5m; }
}

// class SpecialWallet : WalletPayment { }       // error CS0509: cannot derive from sealed type

class AbstractSealed
{
    static void Main()
    {
        // Payment p = new Payment(10);             // error: cannot create abstract class
        Payment[] payments = { new CardPayment(2500m), new WalletPayment(1200m) };
        foreach (Payment p in payments) p.Process();

        Console.WriteLine("Payment is abstract     : " + typeof(Payment).IsAbstract);
        Console.WriteLine("WalletPayment is sealed : " + typeof(WalletPayment).IsSealed);
        Console.WriteLine("System.String is sealed : " + typeof(string).IsSealed);
    }
}
