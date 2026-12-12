// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - structs and enums
// A struct with a constructor and methods (value semantics), an enum with
// explicit values, enum parsing and iteration, and a [Flags] enum.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

struct Point
{
    public double X { get; }
    public double Y { get; }
    public Point(double x, double y) { X = x; Y = y; }
    public double DistanceTo(Point p)
    {
        double dx = X - p.X, dy = Y - p.Y;
        return Math.Sqrt(dx * dx + dy * dy);
    }
    public override string ToString() { return "(" + X + ", " + Y + ")"; }
}

enum Semester { First = 1, Second, Third, Fourth, Fifth, Sixth, Seventh, Eighth }

[Flags]
enum Permission { None = 0, Read = 1, Write = 2, Execute = 4, All = Read | Write | Execute }

class StructEnum
{
    static void Main()
    {
        Point a = new Point(0, 0), b = new Point(3, 4);
        Point c = default(Point);               // all fields zero
        Console.WriteLine("a={0} b={1} distance={2}", a, b, a.DistanceTo(b));
        Console.WriteLine("default(Point) = " + c);

        Semester s = Semester.Sixth;
        Console.WriteLine("\nSemester: {0} = {1}", s, (int)s);
        Semester parsed = (Semester)Enum.Parse(typeof(Semester), "Eighth");
        Console.WriteLine("Parsed \"Eighth\" -> " + (int)parsed);
        Console.Write("All semesters: ");
        foreach (Semester x in Enum.GetValues(typeof(Semester)))
            Console.Write(x + " ");
        Console.WriteLine();

        switch (s)
        {
            case Semester.Sixth: Console.WriteLine("NET Centric Computing is taught now"); break;
            default: Console.WriteLine("Other semester"); break;
        }

        Permission p = Permission.Read | Permission.Write;
        Console.WriteLine("\nFlags: " + p);
        Console.WriteLine("Has Write   : " + p.HasFlag(Permission.Write));
        Console.WriteLine("Has Execute : " + ((p & Permission.Execute) != 0));
        p |= Permission.Execute;
        Console.WriteLine("After adding Execute: " + p + " (== All: " + (p == Permission.All) + ")");
    }
}
