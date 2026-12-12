// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - newer C# features (C# 8/9/10)
// Records (value equality, with-expressions), init-only setters, switch
// expressions with property patterns, nullable reference types, using
// declarations, top-level-style static async Main, and string interpolation.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable enable
using System;
using System.Collections.Generic;
using System.IO;
using System.Threading.Tasks;

public record Student(string Name, string Program, double Gpa);   // positional record

public class Course
{
    public string Code { get; init; } = "";      // can be set only during initialization
    public int Credits { get; init; }
}

public static class Program
{
    static string Classify(Student s) => s switch               // switch expression
    {
        { Gpa: >= 3.6 } => "Distinction",                       // property + relational pattern
        { Gpa: >= 3.0, Program: "CSIT" } => "Good CSIT standing",
        { Gpa: < 2.0 } => "Probation",
        _ => "Pass"
    };

    static int? FindLength(string? text) => text?.Length;       // nullable reference type

    public static async Task Main()
    {
        var a = new Student("Asha", "CSIT", 3.7);
        var b = new Student("Asha", "CSIT", 3.7);
        Console.WriteLine($"Record ToString : {a}");
        Console.WriteLine($"Value equality  : {a == b}");      // true: compares contents
        var c = a with { Gpa = 3.1 };                            // non-destructive copy
        Console.WriteLine($"with-expression : {c}");
        var (name, program, gpa) = c;                            // deconstruction
        Console.WriteLine($"Deconstructed   : {name}, {program}, {gpa}");

        foreach (var s in new List<Student> { a, c, new("Bibek", "BIT", 1.8), new("Chiran", "BBA", 2.9) })
            Console.WriteLine($"{s.Name,-7} -> {Classify(s)}");

        var course = new Course { Code = "CSC378", Credits = 3 };
        // course.Credits = 4;                                   // error: init-only
        Console.WriteLine($"Course {course.Code} has {course.Credits} credits");

        Console.WriteLine($"FindLength(null) is null: {FindLength(null) is null}");

        string path = Path.GetTempFileName();
        using var writer = new StreamWriter(path);              // disposed at end of scope
        await writer.WriteLineAsync("using declaration");
        Console.WriteLine($"Index from end: {"NetCore"[^1]}, range: {"NetCore"[0..3]}");
    }
}
