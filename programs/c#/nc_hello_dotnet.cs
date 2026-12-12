// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries / Unit 2: Compilation and execution (CLI, MSIL, CLR)
// The smallest C# program, plus a look at the runtime that executes it:
// command-line arguments, the CLR version, and the assembly the compiler produced.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run -- Ram Sita   (.NET 6+)
// (.NET SDK: `dotnet new console`, paste into Program.cs, `dotnet run -- Ram Sita`)
using System;
using System.Reflection;

namespace NetCentric
{
    class Program
    {
        // Main is the entry point. The compiler (csc, run by dotnet build) turns this source into
        // MSIL inside an assembly (.exe/.dll); the CLR's JIT compiles MSIL to
        // native code when a method is first called.
        static int Main(string[] args)
        {
            Console.WriteLine("Hello, .NET!");

            if (args.Length == 0)
                Console.WriteLine("No command-line arguments given.");
            for (int i = 0; i < args.Length; i++)
                Console.WriteLine("args[{0}] = {1}", i, args[i]);

            Assembly asm = Assembly.GetExecutingAssembly();
            Console.WriteLine("Assembly name   : " + asm.GetName().Name);
            Console.WriteLine("CLR version     : " + Environment.Version);
            Console.WriteLine("OS              : " + Environment.OSVersion);
            Console.WriteLine("64-bit process  : " + Environment.Is64BitProcess);
            Console.WriteLine("Type of Program : " + typeof(Program).FullName);

            return 0; // exit code returned to the operating system
        }
    }
}
