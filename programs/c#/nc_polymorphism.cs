// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Applying polymorphism in code extensibility
// Compile-time polymorphism (method and operator overloading) and run-time
// polymorphism: new shapes can be added without changing the code that uses them.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;

abstract class Shape
{
    public abstract double Area();
    public virtual string Name { get { return GetType().Name; } }
}

class Circle : Shape
{
    private readonly double r;
    public Circle(double r) { this.r = r; }
    public override double Area() { return Math.PI * r * r; }
}

class Rectangle : Shape
{
    private readonly double w, h;
    public Rectangle(double w, double h) { this.w = w; this.h = h; }
    public override double Area() { return w * h; }
}

// Added later: the report code below does not change at all.
class Triangle : Shape
{
    private readonly double b, h;
    public Triangle(double b, double h) { this.b = b; this.h = h; }
    public override double Area() { return 0.5 * b * h; }
}

struct Complex
{
    public double Re, Im;
    public Complex(double re, double im) { Re = re; Im = im; }
    // operator overloading
    public static Complex operator +(Complex a, Complex b) { return new Complex(a.Re + b.Re, a.Im + b.Im); }
    public static Complex operator *(Complex a, Complex b)
    {
        return new Complex(a.Re * b.Re - a.Im * b.Im, a.Re * b.Im + a.Im * b.Re);
    }
    public override string ToString() { return string.Format("{0} + {1}i", Re, Im); }
}

class Polymorphism
{
    // method overloading: same name, different parameter lists
    static int Add(int a, int b) { return a + b; }
    static double Add(double a, double b) { return a + b; }
    static string Add(string a, string b) { return a + b; }

    static void Report(IEnumerable<Shape> shapes)
    {
        double total = 0;
        foreach (Shape s in shapes)
        {
            Console.WriteLine("  {0,-10} area = {1,8:F2}", s.Name, s.Area()); // dynamic dispatch
            total += s.Area();
        }
        Console.WriteLine("  Total area = {0:F2}", total);
    }

    static void Main()
    {
        Console.WriteLine("Overloading: {0}, {1}, {2}", Add(2, 3), Add(2.5, 0.25), Add("Net", "Core"));
        var z = new Complex(1, 2) + new Complex(3, 4);
        var w = new Complex(1, 2) * new Complex(3, 4);
        Console.WriteLine("Operator +: " + z + "   Operator *: " + w);

        Console.WriteLine("Run-time polymorphism:");
        Report(new List<Shape> { new Circle(1), new Rectangle(2, 3), new Triangle(4, 5) });
    }
}
