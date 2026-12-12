// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Constructor
// Default, parameterized and overloaded constructors, constructor chaining
// with this(...), object initializers, static fields and a static constructor,
// readonly fields, and a static class.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class Student
{
    public static int Count;                 // shared by all objects
    public static readonly string College;   // set once in static constructor

    public readonly int Id;                  // can only be set in a constructor
    public string Name;
    public string Program;

    static Student()                         // runs once, before first use of the class
    {
        College = "Amrit Campus";
        Console.WriteLine("[static constructor ran]");
    }

    public Student() : this("Unknown", "BSc CSIT") { }   // chains to the 2-arg version

    public Student(string name) : this(name, "BSc CSIT") { }

    public Student(string name, string program)
    {
        Count++;
        Id = Count;
        Name = name;
        Program = program;
    }

    public override string ToString()
    {
        return string.Format("#{0} {1} ({2}, {3})", Id, Name, Program, College);
    }
}

static class MathUtil                         // static class: only static members, no instances
{
    public static int Square(int x) { return x * x; }
}

class ClassConstructor
{
    static void Main()
    {
        Console.WriteLine("Before creating objects");
        Student a = new Student();
        Student b = new Student("Hari");
        Student c = new Student("Gita", "BIT");
        Student d = new Student { Name = "Ram", Program = "BCA" };   // object initializer

        foreach (Student s in new[] { a, b, c, d })
            Console.WriteLine(s);
        Console.WriteLine("Student.Count = " + Student.Count);
        Console.WriteLine("MathUtil.Square(9) = " + MathUtil.Square(9));
    }
}
