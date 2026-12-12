// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Arrays and String
// Single-dimensional, rectangular (multi-dimensional) and jagged arrays,
// the System.Array helpers (Sort, Reverse, IndexOf, Copy), and params arrays.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class Arrays
{
    // params lets callers pass any number of arguments as an array
    static int Sum(params int[] values)
    {
        int total = 0;
        foreach (int v in values) total += v;
        return total;
    }

    static void Print(string label, int[] a)
    {
        Console.WriteLine(label + string.Join(" ", a));
    }

    static void Main()
    {
        // 1-D array
        int[] marks = { 72, 45, 88, 91, 60 };
        Print("marks           : ", marks);
        Console.WriteLine("Length          : " + marks.Length);

        int[] copy = new int[marks.Length];
        Array.Copy(marks, copy, marks.Length);
        Array.Sort(copy);
        Print("sorted copy     : ", copy);
        Array.Reverse(copy);
        Print("reversed        : ", copy);
        Console.WriteLine("IndexOf(88)     : " + Array.IndexOf(marks, 88));

        // Rectangular 2-D array: matrix addition
        int[,] a = { { 1, 2, 3 }, { 4, 5, 6 } };
        int[,] b = { { 6, 5, 4 }, { 3, 2, 1 } };
        int[,] c = new int[2, 3];
        Console.WriteLine("\nMatrix A + B (rows={0}, cols={1}):", a.GetLength(0), a.GetLength(1));
        for (int i = 0; i < a.GetLength(0); i++)
        {
            for (int j = 0; j < a.GetLength(1); j++)
            {
                c[i, j] = a[i, j] + b[i, j];
                Console.Write(c[i, j] + " ");
            }
            Console.WriteLine();
        }

        // Jagged array: array of arrays, rows can differ in length
        int[][] triangle = new int[5][];
        for (int i = 0; i < triangle.Length; i++)
        {
            triangle[i] = new int[i + 1];
            triangle[i][0] = triangle[i][i] = 1;
            for (int j = 1; j < i; j++)
                triangle[i][j] = triangle[i - 1][j - 1] + triangle[i - 1][j];
        }
        Console.WriteLine("\nPascal's triangle (jagged array):");
        foreach (int[] row in triangle)
            Console.WriteLine(string.Join(" ", row));

        Console.WriteLine("\nSum(1,2,3)         = " + Sum(1, 2, 3));
        Console.WriteLine("Sum(marks)         = " + Sum(marks));
        Console.WriteLine("Sum()              = " + Sum());
    }
}
