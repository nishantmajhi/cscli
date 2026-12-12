// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Partial class
// A partial class is split across several declarations (normally several
// files, e.g. designer-generated code + your code) and merged by the compiler.
// Partial methods let generated code offer optional hooks.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;

// ---- part 1 (imagine this is Customer.Generated.cs, produced by a tool) ----
partial class Customer
{
    public int Id { get; set; }
    public string Name { get; set; }

    partial void OnNameChanged();          // declaration only; implementation optional

    public void Rename(string newName)
    {
        Name = newName;
        OnNameChanged();                   // removed by compiler if not implemented
    }
}

// ---- part 2 (imagine this is Customer.cs, written by the developer) ----
partial class Customer
{
    public string Display() { return "Customer " + Id + ": " + Name; }

    partial void OnNameChanged()
    {
        Console.WriteLine("  (hook) name changed to " + Name);
    }
}

class PartialClass
{
    static void Main()
    {
        var c = new Customer { Id = 7, Name = "Bikash" };
        Console.WriteLine(c.Display());
        c.Rename("Bikash Thapa");
        Console.WriteLine(c.Display());
        Console.WriteLine("Members come from both parts: " +
                          typeof(Customer).GetMethod("Display").Name + ", " +
                          typeof(Customer).GetProperty("Name").Name);
    }
}
