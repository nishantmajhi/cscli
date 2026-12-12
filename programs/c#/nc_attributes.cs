// Course: CSC378 NET Centric Computing
// Unit 1: Attributes - Attribute classes, named and positional parameters,
// attribute targets, specifying multiple attributes
// Defines custom attributes, applies them to classes/methods/properties/return
// values, and reads them back with reflection. Also uses built-in [Obsolete],
// [Conditional] and [Serializable].
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (expect warning CS0618 for [Obsolete])   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Diagnostics;
using System.Reflection;

// AttributeUsage says where the attribute may be applied and whether it may repeat
[AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = true)]
class AuthorAttribute : Attribute
{
    public string Name { get; }          // positional parameter (constructor argument)
    public string Version { get; set; }  // named parameter (public settable property)
    public AuthorAttribute(string name) { Name = name; Version = "1.0"; }
}

[AttributeUsage(AttributeTargets.Property)]
class RangeCheckAttribute : Attribute
{
    public int Min { get; }
    public int Max { get; }
    public RangeCheckAttribute(int min, int max) { Min = min; Max = max; }
}

[AttributeUsage(AttributeTargets.ReturnValue)]
class NotNegativeAttribute : Attribute { }

[Author("Sita")]                                   // positional only
[Author("Ram", Version = "2.1")]                   // positional + named; AllowMultiple = true
[Serializable]
class Student
{
    [RangeCheck(0, 100)] public int Marks { get; set; }
    [RangeCheck(16, 60)] public int Age { get; set; }

    [Author("Hari"), Obsolete("Use ComputeGrade instead")]   // two attributes in one list
    public string OldGrade() { return Marks >= 40 ? "Pass" : "Fail"; }

    [return: NotNegative]                           // explicit attribute target
    public int ComputeGrade() { return Marks / 10; }
}

class Attributes
{
    [Conditional("DEBUG")]                          // calls removed unless DEBUG is defined
    static void DebugLog(string msg) { Console.WriteLine("DEBUG: " + msg); }

    // simple validator driven entirely by attributes
    static void Validate(object obj)
    {
        foreach (PropertyInfo p in obj.GetType().GetProperties())
        {
            var rc = (RangeCheckAttribute)Attribute.GetCustomAttribute(p, typeof(RangeCheckAttribute));
            if (rc == null) continue;
            int v = (int)p.GetValue(obj);
            bool ok = v >= rc.Min && v <= rc.Max;
            Console.WriteLine("  {0}={1} must be in [{2},{3}] -> {4}", p.Name, v, rc.Min, rc.Max, ok ? "OK" : "INVALID");
        }
    }

    static void Main()
    {
        Type t = typeof(Student);
        Console.WriteLine("Class-level authors:");
        foreach (AuthorAttribute a in t.GetCustomAttributes(typeof(AuthorAttribute), false))
            Console.WriteLine("  " + a.Name + " v" + a.Version);
        Console.WriteLine("Student is [Serializable]: " + t.IsSerializable);

        MethodInfo m = t.GetMethod("OldGrade");
        foreach (object attr in m.GetCustomAttributes(false))
            Console.WriteLine("OldGrade has: " + attr.GetType().Name);

        MethodInfo cg = t.GetMethod("ComputeGrade");
        Console.WriteLine("ComputeGrade return has [NotNegative]: " +
            cg.ReturnParameter.IsDefined(typeof(NotNegativeAttribute), false));

        Console.WriteLine("Validating student:");
        Validate(new Student { Marks = 85, Age = 12 });

        DebugLog("only printed when compiled with -define:DEBUG");
        var s = new Student { Marks = 55 };
        Console.WriteLine("Obsolete method still callable: " + s.OldGrade());
    }
}
