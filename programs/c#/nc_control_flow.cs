// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Basic language constructs (control flow)
// if/else, switch (string cases, stacked labels), 'is' type patterns, the
// conditional operator, while, do-while, for, foreach, break and continue.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class ControlFlow
{
    static string Grade(int marks)
    {
        if (marks >= 80) return "Distinction";
        else if (marks >= 60) return "First Division";
        else if (marks >= 45) return "Second Division";
        else return "Fail";
    }

    static string DayType(string day)
    {
        switch (day.ToLower())
        {
            case "saturday":
                return "Holiday";
            case "sunday":
            case "monday":
            case "tuesday":
            case "wednesday":
            case "thursday":
                return "Working day";
            case "friday":
                return "Half day";
            default:
                return "Unknown";
        }
    }

    // type patterns (C# 7): test the type and bind a variable in one step,
    // with 'is' in an if, or as switch cases with an optional 'when' guard.
    static string Describe(object o)
    {
        if (o is string s) return "string of length " + s.Length;
        switch (o)
        {
            case null:
                return "null";
            case int n when n < 0:
                return "negative int " + n;
            case int m:
                return "int " + m;
            default:
                return "other type " + o.GetType().Name;
        }
    }

    static void Main()
    {
        foreach (int m in new[] { 92, 67, 50, 30 })
            Console.WriteLine("{0} marks -> {1}", m, Grade(m));

        Console.WriteLine("Saturday -> " + DayType("Saturday"));
        Console.WriteLine("Friday   -> " + DayType("Friday"));
        Console.WriteLine(Describe(-3) + "; " + Describe(7) + "; " + Describe("hi") + "; " + Describe(2.5));

        int x = 7;
        Console.WriteLine("7 is " + (x % 2 == 0 ? "even" : "odd"));

        Console.Write("for (skip 3 with continue, stop at 6 with break): ");
        for (int i = 1; i <= 10; i++)
        {
            if (i == 3) continue;
            if (i == 6) break;
            Console.Write(i + " ");
        }
        Console.WriteLine();

        int n = 12345, sum = 0;
        while (n > 0) { sum += n % 10; n /= 10; }
        Console.WriteLine("while: digit sum of 12345 = " + sum);

        int k = 0;
        do { k++; } while (k < 0);   // body runs at least once
        Console.WriteLine("do-while ran " + k + " time(s) although condition was false");

        string[] langs = { "C#", "F#", "VB.NET" };
        foreach (string lang in langs)
            Console.WriteLine("foreach: " + lang);
    }
}
