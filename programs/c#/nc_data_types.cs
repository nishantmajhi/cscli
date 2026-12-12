// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Basic language constructs (types)
// Built-in value types and their ranges, var, const, implicit/explicit
// conversions, nullable types (int?, ??), value vs reference semantics, boxing.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;

class Point { public int X; }          // class  -> reference type
struct PointS { public int X; }        // struct -> value type

class DataTypes
{
    static void Main()
    {
        // ---- built-in types (aliases of System types) ----
        int i = 42;              // System.Int32
        long l = 9000000000L;    // System.Int64
        double d = 3.14159;      // System.Double
        float f = 2.5f;          // System.Single
        decimal m = 19.99m;      // System.Decimal (money)
        char c = 'A';            // System.Char (UTF-16)
        bool b = true;           // System.Boolean
        string s = "text";       // System.String (reference type)
        var inferred = 10.5;     // compiler infers double
        const double Pi = 3.14159265;

        Console.WriteLine("int     {0,-12} range {1} .. {2}", i, int.MinValue, int.MaxValue);
        Console.WriteLine("long    {0,-12} size {1} bytes", l, sizeof(long));
        Console.WriteLine("double  {0,-12} float {1}  decimal {2}", d, f, m);
        Console.WriteLine("char    {0} (code {1})  bool {2}  string \"{3}\"", c, (int)c, b, s);
        Console.WriteLine("var inferred type: " + inferred.GetType().Name + ", const Pi = " + Pi);

        // ---- conversions ----
        long widened = i;                 // implicit (no data loss)
        int narrowed = (int)d;            // explicit cast truncates
        int parsed = int.Parse("123");
        int ok;
        bool success = int.TryParse("12x", out ok);
        Console.WriteLine("\nwidened={0} narrowed={1} parsed={2} TryParse(\"12x\")={3}",
                          widened, narrowed, parsed, success);
        Console.WriteLine("Convert.ToInt32(\"77\") = " + Convert.ToInt32("77"));
        try
        {
            checked { int big = int.MaxValue; big++; }
        }
        catch (OverflowException)
        {
            Console.WriteLine("checked block detected integer overflow");
        }

        // ---- nullable value types ----
        int? marks = null;
        Console.WriteLine("\nmarks.HasValue = " + marks.HasValue);
        Console.WriteLine("marks ?? 0     = " + (marks ?? 0));   // null-coalescing
        marks = 85;
        Console.WriteLine("marks.Value    = " + marks.Value);
        string name = null;
        Console.WriteLine("name?.Length   = " + (name?.Length == null ? "null" : "not null"));

        // ---- value vs reference semantics ----
        PointS v1 = new PointS { X = 1 };
        PointS v2 = v1;          // copies the whole value
        v2.X = 99;
        Point r1 = new Point { X = 1 };
        Point r2 = r1;           // copies the reference: both point to one object
        r2.X = 99;
        Console.WriteLine("\nstruct copy: v1.X={0} v2.X={1}", v1.X, v2.X);
        Console.WriteLine("class  copy: r1.X={0} r2.X={1}", r1.X, r2.X);

        // ---- boxing and unboxing ----
        int num = 5;
        object boxed = num;      // boxing: value copied into a heap object
        int unboxed = (int)boxed; // unboxing: explicit cast back
        num = 6;
        Console.WriteLine("\nboxed={0} unboxed={1} num={2} boxed is int: {3}",
                          boxed, unboxed, num, boxed is int);
    }
}
