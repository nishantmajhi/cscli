// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Delegate
// Declaring a delegate type, pointing it to static/instance methods, passing
// methods as arguments (callbacks), multicast delegates, and the built-in
// generic delegates Func<>, Action<> and Predicate<>.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;

delegate int Operation(int a, int b);     // a type-safe "function pointer" type
delegate void Notify(string message);

class Calculator
{
    public static int Add(int a, int b) { return a + b; }
    public static int Multiply(int a, int b) { return a * b; }
    private readonly int offset;
    public Calculator(int offset) { this.offset = offset; }
    public int AddWithOffset(int a, int b) { return a + b + offset; }   // instance method
}

class Delegates
{
    // higher-order method: receives behaviour as a parameter
    static int Apply(int[] data, int seed, Operation op)
    {
        int result = seed;
        foreach (int x in data) result = op(result, x);
        return result;
    }

    static void ToConsole(string m) { Console.WriteLine("  console: " + m); }
    static void ToLog(string m) { Console.WriteLine("  log    : [" + DateTime.Now.ToString("HH:mm") + "] " + m); }

    static void Main()
    {
        Operation op = Calculator.Add;
        Console.WriteLine("op(3,4) with Add      = " + op(3, 4));
        op = new Operation(Calculator.Multiply);
        Console.WriteLine("op(3,4) with Multiply = " + op.Invoke(3, 4));
        op = new Calculator(100).AddWithOffset;
        Console.WriteLine("op(3,4) instance      = " + op(3, 4));

        int[] data = { 1, 2, 3, 4, 5 };
        Console.WriteLine("Sum via callback      = " + Apply(data, 0, Calculator.Add));
        Console.WriteLine("Product via callback  = " + Apply(data, 1, Calculator.Multiply));

        // multicast: one call invokes every method in the invocation list
        Notify n = ToConsole;
        n += ToLog;
        Console.WriteLine("Multicast with " + n.GetInvocationList().Length + " targets:");
        n("Exam results published");
        n -= ToConsole;
        Console.WriteLine("After removing ToConsole:");
        n("Second notice");

        // built-in generic delegates
        Func<double, double, double> power = Math.Pow;
        Action<string> greet = name => Console.WriteLine("Hello, " + name);
        Predicate<int> isEven = x => x % 2 == 0;
        Console.WriteLine("Func power(2,10) = " + power(2, 10));
        greet("Delegate");
        Console.WriteLine("Predicate isEven(10) = " + isEven(10));
        Console.WriteLine("Array.FindAll(data, isEven) = " + string.Join(",", Array.FindAll(data, isEven)));
    }
}
