// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Generics
// Generic methods, a generic class (a type-safe stack), generic constraints
// (where T : IComparable<T>, new(), class), a generic interface, and
// default(T). Generics give type safety and avoid boxing.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Collections.Generic;

class MyStack<T>
{
    private T[] items = new T[2];
    private int top;
    public int Count { get { return top; } }

    public void Push(T item)
    {
        if (top == items.Length) Array.Resize(ref items, items.Length * 2);
        items[top++] = item;
    }
    public T Pop()
    {
        if (top == 0) throw new InvalidOperationException("Stack empty");
        return items[--top];
    }
    public T PeekOrDefault() { return top == 0 ? default(T) : items[top - 1]; }
}

interface IRepository<T> where T : class
{
    void Add(T item);
    IEnumerable<T> GetAll();
}

class MemoryRepository<T> : IRepository<T> where T : class
{
    private readonly List<T> store = new List<T>();
    public void Add(T item) { store.Add(item); }
    public IEnumerable<T> GetAll() { return store; }
}

class Book { public string Title = "Untitled"; public override string ToString() { return Title; } }

class Pair<TFirst, TSecond>
{
    public TFirst First; public TSecond Second;
    public Pair(TFirst f, TSecond s) { First = f; Second = s; }
    public override string ToString() { return "(" + First + ", " + Second + ")"; }
}

class Generics
{
    static void Swap<T>(ref T a, ref T b) { T t = a; a = b; b = t; }

    static T Max<T>(params T[] values) where T : IComparable<T>
    {
        T best = values[0];
        foreach (T v in values) if (v.CompareTo(best) > 0) best = v;
        return best;
    }

    static T Create<T>() where T : new() { return new T(); }

    static void Main()
    {
        int x = 1, y = 2;
        Swap(ref x, ref y);                       // T inferred as int
        string s1 = "left", s2 = "right";
        Swap<string>(ref s1, ref s2);
        Console.WriteLine("Swap: x={0} y={1} s1={2} s2={3}", x, y, s1, s2);
        Console.WriteLine("Max<int>    = " + Max(4, 19, 7));
        Console.WriteLine("Max<string> = " + Max("pear", "apple", "zebra"));

        var stack = new MyStack<double>();
        stack.Push(1.5); stack.Push(2.5); stack.Push(3.5);
        Console.WriteLine("MyStack<double> pop: " + stack.Pop() + ", count now " + stack.Count);
        Console.WriteLine("Empty MyStack<string>.PeekOrDefault() is null: " +
                          (new MyStack<string>().PeekOrDefault() == null));

        IRepository<Book> repo = new MemoryRepository<Book>();
        repo.Add(Create<Book>());
        repo.Add(new Book { Title = "C# 8.0 and .NET Core 3.0" });
        Console.WriteLine("Books: " + string.Join("; ", repo.GetAll()));

        var p = new Pair<string, int>("Roll", 42);
        Console.WriteLine("Pair: " + p + "  type: " + p.GetType().Name);
        Console.WriteLine("default(int)={0}, default(bool)={1}", default(int), default(bool));
    }
}
