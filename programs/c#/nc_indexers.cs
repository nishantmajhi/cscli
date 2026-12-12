// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Indexers
// Indexers let an object be used with [] like an array: an int indexer with
// bounds checking, an overloaded string indexer, and a two-dimensional indexer.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class MarkSheet
{
    private readonly string[] subjects;
    private readonly int[] marks;

    public MarkSheet(params string[] subjects)
    {
        this.subjects = subjects;
        marks = new int[subjects.Length];
    }

    // indexer by position
    public int this[int index]
    {
        get
        {
            if (index < 0 || index >= marks.Length)
                throw new IndexOutOfRangeException("No subject at " + index);
            return marks[index];
        }
        set
        {
            if (value < 0 || value > 100) throw new ArgumentOutOfRangeException("value");
            marks[index] = value;
        }
    }

    // overloaded indexer by subject name
    public int this[string subject]
    {
        get { return this[Array.IndexOf(subjects, subject)]; }
        set { this[Array.IndexOf(subjects, subject)] = value; }
    }

    public int Length { get { return marks.Length; } }
    public string SubjectAt(int i) { return subjects[i]; }
}

class Matrix
{
    private readonly double[,] data;
    public Matrix(int r, int c) { data = new double[r, c]; }
    public double this[int row, int col]       // two-parameter indexer
    {
        get { return data[row, col]; }
        set { data[row, col] = value; }
    }
}

class Indexers
{
    static void Main()
    {
        var ms = new MarkSheet("NCC", "Compiler", "AI");
        ms[0] = 78;              // int indexer
        ms["Compiler"] = 65;     // string indexer
        ms["AI"] = 90;
        for (int i = 0; i < ms.Length; i++)
            Console.WriteLine("{0,-9}: {1}", ms.SubjectAt(i), ms[i]);
        Console.WriteLine("ms[\"AI\"] = " + ms["AI"]);

        try { ms[1] = 150; }
        catch (ArgumentOutOfRangeException) { Console.WriteLine("Rejected mark 150"); }
        try { Console.WriteLine(ms[5]); }
        catch (IndexOutOfRangeException e) { Console.WriteLine("Error: " + e.Message); }

        var m = new Matrix(2, 2);
        m[0, 0] = 1.5; m[1, 1] = 2.5;
        Console.WriteLine("Matrix diagonal: {0}, {1}", m[0, 0], m[1, 1]);
    }
}
