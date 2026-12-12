// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - basic language constructs
// Iterative factorial: reads n from the console, multiplies n x (n-1) x ... x 2
// in a for loop and prints the result. A long holds results up to 20!.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class Factorial
{
    static long Compute(int n)
    {
        long product = 1;
        for (int i = n; i > 1; i--)
        {
            product *= i;
        }
        return product;
    }

    static void Main()
    {
        Console.Write("Enter a number: ");
        int num = Convert.ToInt32(Console.ReadLine());

        if (num < 0)
        {
            Console.WriteLine("Factorial of negative number can't be calculated!");
            return;
        }

        Console.WriteLine("Factorial of " + num + " = " + Compute(num));
    }
}
