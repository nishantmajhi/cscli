// Course: CSC378 NET Centric Computing
// Unit 2: .NET Architecture - CLI, MSIL and CLR; compilation and execution
// The C# compiler emits MSIL (CIL) into an assembly; the CLR loads it, the JIT
// compiles each method to native code on first call, and the GC manages memory.
// This program inspects its own assembly: metadata, the IL bytes of a method
// (decoded to opcode names), the Common Type System aliases, JIT timing and GC.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
// Also try: dotnet build (-> bin/Debug/net*/Demo.dll), dotnet bin/Debug/net*/Demo.dll, dotnet publish -c Release
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Reflection;
using System.Reflection.Emit;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

public static class Architecture
{
    public static int AddAndDouble(int a, int b)
    {
        int sum = a + b;
        return sum * 2;
    }

    public static void Main()
    {
        // ---------- the runtime and the assembly ----------
        Assembly asm = typeof(Architecture).Assembly;
        Console.WriteLine($"Runtime       : {RuntimeInformation.FrameworkDescription} on {RuntimeInformation.OSDescription}");
        Console.WriteLine($"Process arch  : {RuntimeInformation.ProcessArchitecture}");
        Console.WriteLine($"Assembly      : {asm.GetName().Name} v{asm.GetName().Version}");
        Console.WriteLine($"Location      : {System.IO.Path.GetFileName(asm.Location)} (IL + metadata, not native code)");
        Console.WriteLine($"Entry point   : {asm.EntryPoint?.DeclaringType?.Name}.{asm.EntryPoint?.Name}");

        // ---------- Common Type System: C# keywords are aliases of CTS types ----------
        Console.WriteLine("\nCTS aliases   : int=" + typeof(int).FullName + ", string=" + typeof(string).FullName +
                          ", double=" + typeof(double).FullName + ", bool=" + typeof(bool).FullName);
        Console.WriteLine($"Value type?   : int {typeof(int).IsValueType}, string {typeof(string).IsValueType}");

        // ---------- MSIL of AddAndDouble ----------
        MethodInfo method = typeof(Architecture).GetMethod(nameof(AddAndDouble))!;
        byte[] il = method.GetMethodBody()!.GetILAsByteArray()!;
        Console.WriteLine($"\nIL of {method.Name} ({il.Length} bytes): {BitConverter.ToString(il)}");
        foreach (string line in Disassemble(il)) Console.WriteLine("  " + line);
        Console.WriteLine("(the evaluation stack machine: ldarg pushes, add pops two and pushes one, ret returns the top)");

        // ---------- JIT: the first call compiles, later calls reuse native code ----------
        var sw = Stopwatch.StartNew();
        AddAndDouble(1, 2);
        long first = sw.ElapsedTicks;
        sw.Restart();
        AddAndDouble(3, 4);
        long second = sw.ElapsedTicks;
        Console.WriteLine($"\nFirst call {first} ticks (includes JIT), second call {second} ticks");

        // ---------- managed heap and garbage collector ----------
        long before = GC.GetTotalMemory(true);
        long during = AllocateTemporaryObjects();       // the list is unreachable once this returns
        GC.Collect();                                   // normally the CLR decides when to collect
        long after = GC.GetTotalMemory(true);
        Console.WriteLine($"Heap: before {before / 1024} KB, with 1000 KB allocated {during / 1024} KB, after GC {after / 1024} KB");
        Console.WriteLine($"GC generations: {GC.MaxGeneration + 1}, collections of gen 0 so far: {GC.CollectionCount(0)}");
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    static long AllocateTemporaryObjects()
    {
        var garbage = new List<byte[]>();
        for (int i = 0; i < 1000; i++) garbage.Add(new byte[1024]);   // 1000 KB on the managed heap
        return GC.GetTotalMemory(false);
    }

    // decode IL bytes using the opcode table from System.Reflection.Emit
    static IEnumerable<string> Disassemble(byte[] il)
    {
        var oneByte = new Dictionary<short, OpCode>();
        var twoByte = new Dictionary<short, OpCode>();
        foreach (FieldInfo f in typeof(OpCodes).GetFields(BindingFlags.Public | BindingFlags.Static))
        {
            var op = (OpCode)f.GetValue(null)!;
            if (op.Size == 1) oneByte[op.Value] = op; else twoByte[(short)(op.Value & 0xFF)] = op;
        }
        int pos = 0;
        while (pos < il.Length)
        {
            int start = pos;
            OpCode op = il[pos] == 0xFE ? twoByte[il[++pos]] : oneByte[il[pos]];
            pos++;
            int operandSize = op.OperandType switch
            {
                OperandType.InlineNone => 0,
                OperandType.ShortInlineBrTarget or OperandType.ShortInlineI or OperandType.ShortInlineVar => 1,
                OperandType.InlineVar => 2,
                OperandType.InlineI8 or OperandType.InlineR => 8,
                _ => 4
            };
            string operand = operandSize switch
            {
                0 => "",
                1 => " " + (sbyte)il[pos],
                2 => " " + BitConverter.ToInt16(il, pos),
                4 => " " + BitConverter.ToInt32(il, pos),
                _ => " " + BitConverter.ToInt64(il, pos)
            };
            pos += operandSize;
            yield return $"IL_{start:X4}: {op.Name}{operand}";
        }
    }
}
