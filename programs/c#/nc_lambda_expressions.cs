// Course: CSC378 NET Centric Computing
// Unit 1: LINQ Fundamentals - Lambda Expressions
// Expression lambdas and statement lambdas, lambdas with Func/Action,
// closures capturing outer variables, lambdas as arguments to List<T> methods,
// and expression trees (code as data, used by LINQ providers like EF Core).
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;
using System.Linq.Expressions;

class LambdaExpressions
{
    static Func<int, int> MakeMultiplier(int factor)
    {
        return x => x * factor;          // 'factor' is captured (closure)
    }

    static void Main()
    {
        Func<int, int> square = x => x * x;                 // expression lambda
        Func<int, int, int> max = (a, b) => a > b ? a : b;
        Func<string> hello = () => "no parameters";
        Action<string, int> repeat = (s, n) =>              // statement lambda
        {
            for (int i = 0; i < n; i++) Console.Write(s);
            Console.WriteLine();
        };

        Console.WriteLine("square(7) = " + square(7));
        Console.WriteLine("max(4,9)  = " + max(4, 9));
        Console.WriteLine("hello()   = " + hello());
        repeat("*-", 5);

        var triple = MakeMultiplier(3);
        Console.WriteLine("closure triple(5) = " + triple(5));

        int counter = 0;
        Action inc = () => counter++;    // modifies the captured variable
        inc(); inc(); inc();
        Console.WriteLine("captured counter = " + counter);

        var names = new List<string> { "Ram", "Shyam", "Hari", "Gita", "Sushma" };
        Console.WriteLine("FindAll(len>3)  : " + string.Join(", ", names.FindAll(n => n.Length > 3)));
        Console.WriteLine("Exists(starts G): " + names.Exists(n => n.StartsWith("G")));
        names.Sort((a, b) => b.Length.CompareTo(a.Length));
        Console.WriteLine("Sorted by length desc: " + string.Join(", ", names));
        names.ForEach(n => Console.Write(n.ToUpper() + " "));
        Console.WriteLine();

        // Expression tree: the lambda is stored as a data structure
        Expression<Func<int, bool>> expr = n => n > 10 && n < 20;
        Console.WriteLine("\nExpression tree : " + expr);
        Console.WriteLine("Body node type  : " + expr.Body.NodeType);
        Func<int, bool> compiled = expr.Compile();
        Console.WriteLine("compiled(15)    : " + compiled(15));
    }
}
