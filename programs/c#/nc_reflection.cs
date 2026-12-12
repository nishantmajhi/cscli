// Course: CSC378 NET Centric Computing
// Unit 1 / Unit 2: Type information, metadata and reflection
// Inspecting a type's fields, properties, methods and constructors at run
// time, creating an instance with Activator, invoking a method and setting a
// property by name - the mechanism frameworks like ASP.NET Core use.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Reflection;

public class Calculator
{
    private int memory;
    public string Brand { get; set; } = "Casio";
    public Calculator() { }
    public Calculator(int memory) { this.memory = memory; }
    public int Add(int a, int b) { return a + b; }
    public double Sqrt(double x) { return Math.Sqrt(x); }
    private string Secret() { return "memory=" + memory; }
}

class ReflectionDemo
{
    static void Main()
    {
        Type t = typeof(Calculator);       // or obj.GetType() or Type.GetType("Calculator")
        Console.WriteLine("Type: {0}, Namespace: {1}, Assembly: {2}",
                          t.Name, t.Namespace ?? "(global)", t.Assembly.GetName().Name);
        Console.WriteLine("IsClass={0} IsPublic={1} BaseType={2}", t.IsClass, t.IsPublic, t.BaseType.Name);

        Console.WriteLine("\nConstructors:");
        foreach (ConstructorInfo c in t.GetConstructors())
            Console.WriteLine("  (" + c.GetParameters().Length + " parameters)");

        Console.WriteLine("Public methods declared in Calculator:");
        foreach (MethodInfo m in t.GetMethods(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly))
        {
            if (m.IsSpecialName) continue;             // skip property get_/set_ methods
            var ps = Array.ConvertAll(m.GetParameters(), p => p.ParameterType.Name + " " + p.Name);
            Console.WriteLine("  {0} {1}({2})", m.ReturnType.Name, m.Name, string.Join(", ", ps));
        }
        Console.WriteLine("Properties:");
        foreach (PropertyInfo p in t.GetProperties())
            Console.WriteLine("  " + p.PropertyType.Name + " " + p.Name);
        Console.WriteLine("Private fields:");
        foreach (FieldInfo f in t.GetFields(BindingFlags.NonPublic | BindingFlags.Instance))
            if (!f.Name.Contains("<")) Console.WriteLine("  " + f.FieldType.Name + " " + f.Name);

        // late binding: create and use an object knowing only names (strings)
        object calc = Activator.CreateInstance(t, 42);
        object sum = t.GetMethod("Add").Invoke(calc, new object[] { 7, 8 });
        Console.WriteLine("\nInvoke Add(7, 8) = " + sum);
        t.GetProperty("Brand").SetValue(calc, "Sharp");
        Console.WriteLine("Brand via reflection = " + t.GetProperty("Brand").GetValue(calc));
        MethodInfo secret = t.GetMethod("Secret", BindingFlags.NonPublic | BindingFlags.Instance);
        Console.WriteLine("Private Secret() = " + secret.Invoke(calc, null));
    }
}
