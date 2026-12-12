// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Method hiding and overriding
// virtual/override gives run-time (dynamic) dispatch; 'new' hides a base
// method so the call depends on the compile-time type of the reference.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class Animal
{
    public virtual string Speak() { return "..."; }    // can be overridden
    public string Kind() { return "Animal"; }            // non-virtual
}

class Dog : Animal
{
    public override string Speak() { return "Woof"; }  // overriding
    public new string Kind() { return "Dog"; }           // hiding (new keyword)
}

class Puppy : Dog
{
    public sealed override string Speak() { return "Yip"; } // no further overriding allowed
}

class MethodHidingOverriding
{
    static void Main()
    {
        Dog d = new Dog();
        Animal a = d;            // same object, different reference types

        Console.WriteLine("Overriding (decided at run time by object type):");
        Console.WriteLine("  Dog ref    .Speak() = " + d.Speak());
        Console.WriteLine("  Animal ref .Speak() = " + a.Speak());

        Console.WriteLine("Hiding (decided at compile time by reference type):");
        Console.WriteLine("  Dog ref    .Kind()  = " + d.Kind());
        Console.WriteLine("  Animal ref .Kind()  = " + a.Kind());

        Animal p = new Puppy();
        Console.WriteLine("Puppy through Animal ref .Speak() = " + p.Speak());
    }
}
