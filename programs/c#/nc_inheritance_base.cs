// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Inheritance, use of "base" keyword
// Single and multilevel inheritance, calling a base-class constructor with
// base(...), calling a base method with base.Method(), protected members,
// and the order in which constructors run.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;

class Person
{
    protected string name;                 // visible to derived classes
    public Person(string name)
    {
        this.name = name;
        Console.WriteLine("  Person constructor");
    }
    public virtual string Describe() { return "Name: " + name; }
}

class Employee : Person                    // Employee IS-A Person
{
    protected decimal salary;
    public Employee(string name, decimal salary) : base(name)   // base constructor first
    {
        this.salary = salary;
        Console.WriteLine("  Employee constructor");
    }
    public override string Describe()
    {
        return base.Describe() + ", Salary: " + salary;   // reuse the base version
    }
}

class Manager : Employee                   // multilevel inheritance
{
    private readonly int teamSize;
    public Manager(string name, decimal salary, int teamSize) : base(name, salary)
    {
        this.teamSize = teamSize;
        Console.WriteLine("  Manager constructor");
    }
    public override string Describe()
    {
        return base.Describe() + ", Team: " + teamSize;
    }
    public decimal Bonus() { return salary * 0.10m; }  // protected field from Employee
}

class InheritanceBase
{
    static void Main()
    {
        Console.WriteLine("Creating Manager:");
        Manager m = new Manager("Anita", 120000m, 8);
        Console.WriteLine(m.Describe());
        Console.WriteLine("Bonus: " + m.Bonus());

        Person p = m;                         // upcast: a Manager is a Person
        Console.WriteLine("Via Person reference: " + p.Describe());
        Console.WriteLine("p is Employee: " + (p is Employee));
        Employee e = p as Employee;           // safe downcast
        Console.WriteLine("as Employee != null: " + (e != null));
        Console.WriteLine("Base type of Manager: " + typeof(Manager).BaseType.Name);
    }
}
