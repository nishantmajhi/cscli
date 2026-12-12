// Course: CSC378 NET Centric Computing
// Unit 1: Try statements and Exceptions
// try/catch/finally, multiple catch blocks ordered from specific to general,
// exception filters (when), throwing and re-throwing, a custom exception
// class with InnerException, and the using statement for cleanup.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.IO;

class InsufficientBalanceException : Exception
{
    public decimal Shortfall { get; }
    public InsufficientBalanceException(string message, decimal shortfall) : base(message)
    {
        Shortfall = shortfall;
    }
    public InsufficientBalanceException(string message, Exception inner) : base(message, inner) { }
}

class Account
{
    public decimal Balance { get; private set; } = 1000m;
    public void Withdraw(decimal amount)
    {
        if (amount <= 0) throw new ArgumentOutOfRangeException(nameof(amount), "Amount must be positive");
        if (amount > Balance)
            throw new InsufficientBalanceException("Not enough balance", amount - Balance);
        Balance -= amount;
    }
}

class Exceptions
{
    static int Divide(string a, string b)
    {
        try
        {
            return int.Parse(a) / int.Parse(b);
        }
        catch (FormatException ex)
        {
            Console.WriteLine("  FormatException: " + ex.Message);
        }
        catch (DivideByZeroException ex)
        {
            Console.WriteLine("  DivideByZeroException: " + ex.Message);
        }
        finally
        {
            Console.WriteLine("  finally always runs (a=" + a + ", b=" + b + ")");
        }
        return 0;
    }

    static void LoadConfig()
    {
        try
        {
            File.ReadAllText("no_such_config_file.json");
        }
        catch (FileNotFoundException ex)
        {
            // wrap a low-level exception in a meaningful one, keeping the original
            throw new InvalidOperationException("Configuration could not be loaded", ex);
        }
    }

    static void Main()
    {
        Console.WriteLine("10 / 2 = " + Divide("10", "2"));
        Divide("10", "zero");
        Divide("10", "0");

        var acc = new Account();
        foreach (decimal amt in new[] { 300m, 2000m, -5m })
        {
            try
            {
                acc.Withdraw(amt);
                Console.WriteLine("Withdrew " + amt + ", balance " + acc.Balance);
            }
            catch (InsufficientBalanceException ex) when (ex.Shortfall > 500)   // exception filter
            {
                Console.WriteLine("Large shortfall of " + ex.Shortfall + ": " + ex.Message);
            }
            catch (ArgumentException ex)
            {
                Console.WriteLine(ex.GetType().Name + ": " + ex.Message);
            }
        }

        try { LoadConfig(); }
        catch (Exception ex)
        {
            Console.WriteLine("Caught: " + ex.Message);
            Console.WriteLine("  Inner: " + ex.InnerException.GetType().Name);
        }

        try
        {
            try { throw new NotSupportedException("inner failure"); }
            catch (Exception) { Console.WriteLine("Logging then re-throwing with 'throw;'"); throw; }
        }
        catch (NotSupportedException ex) { Console.WriteLine("Outer caught: " + ex.Message); }

        // using guarantees Dispose even if an exception is thrown inside
        string tmp = Path.GetTempFileName();
        using (StreamWriter w = new StreamWriter(tmp)) { w.WriteLine("data"); }
        File.Delete(tmp);
        Console.WriteLine("using block closed and deleted temp file");
    }
}
