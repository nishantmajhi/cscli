// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - interface
// Defining and implementing interfaces, implementing several interfaces,
// explicit interface implementation, interface inheritance, and the
// framework interfaces IComparable<T> and IDisposable.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Collections.Generic;

interface IPrintable { void Print(); }
interface IShape { double Area(); }
interface ISolid : IShape { double Volume(); }   // interface inheritance

class Cube : ISolid, IPrintable, IComparable<Cube>
{
    public double Side { get; }
    public Cube(double side) { Side = side; }
    public double Area() { return 6 * Side * Side; }
    public double Volume() { return Side * Side * Side; }
    public void Print() { Console.WriteLine("Cube side={0} area={1} volume={2}", Side, Area(), Volume()); }
    public int CompareTo(Cube other) { return Side.CompareTo(other.Side); }   // used by Sort
}

interface IEnglish { string Greet(); }
interface INepali { string Greet(); }

class Greeter : IEnglish, INepali
{
    // explicit implementation: same method name in two interfaces
    string IEnglish.Greet() { return "Hello"; }
    string INepali.Greet() { return "Namaste"; }
}

class Resource : IDisposable
{
    private readonly string name;
    public Resource(string name) { this.name = name; Console.WriteLine("Open " + name); }
    public void Dispose() { Console.WriteLine("Dispose " + name); }
}

class Interfaces
{
    static void Main()
    {
        var cubes = new List<Cube> { new Cube(3), new Cube(1), new Cube(2) };
        cubes.Sort();                                  // uses IComparable<Cube>
        foreach (IPrintable p in cubes) p.Print();

        IShape s = cubes[0];                           // program to the interface
        Console.WriteLine("Area via IShape: " + s.Area());

        var g = new Greeter();
        Console.WriteLine("IEnglish: " + ((IEnglish)g).Greet() + ", INepali: " + ((INepali)g).Greet());

        using (var r = new Resource("file.txt"))       // Dispose called automatically
        {
            Console.WriteLine("Using the resource");
        }
        Console.WriteLine("Cube implements ISolid: " + typeof(ISolid).IsAssignableFrom(typeof(Cube)));
    }
}
