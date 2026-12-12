// Course: CSC378 NET Centric Computing
// Unit 1: Asynchronous Programming - Principle of Asynchrony, Async/Await patterns
// Compares sequential awaiting with starting tasks concurrently and awaiting
// Task.WhenAll; shows async methods returning Task and Task<T>, Task.WhenAny
// with a timeout, exception handling, cancellation, and async file I/O.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Diagnostics;
using System.IO;
using System.Threading;
using System.Threading.Tasks;

class AsyncAwait
{
    // Simulates an I/O-bound call (web request, DB query) that takes 'ms' milliseconds.
    static async Task<int> DownloadAsync(string name, int ms)
    {
        Console.WriteLine("  start  {0} (thread {1})", name, Thread.CurrentThread.ManagedThreadId);
        await Task.Delay(ms);          // thread is released while waiting
        Console.WriteLine("  finish {0}", name);
        return ms / 10;                // pretend size in KB
    }

    static async Task FailingAsync()
    {
        await Task.Delay(50);
        throw new InvalidOperationException("server returned 500");
    }

    static async Task CountAsync(CancellationToken token)
    {
        for (int i = 1; i <= 10; i++)
        {
            token.ThrowIfCancellationRequested();
            Console.Write(i + " ");
            await Task.Delay(100, token);
        }
    }

    static async Task RunAsync()
    {
        var sw = Stopwatch.StartNew();
        Console.WriteLine("Sequential awaits:");
        int a = await DownloadAsync("page1", 300);
        int b = await DownloadAsync("page2", 300);
        Console.WriteLine("  total {0} KB in ~{1} ms\n", a + b, sw.ElapsedMilliseconds / 100 * 100);

        sw.Restart();
        Console.WriteLine("Concurrent with Task.WhenAll:");
        Task<int> t1 = DownloadAsync("page1", 300);     // both started before any await
        Task<int> t2 = DownloadAsync("page2", 300);
        int[] sizes = await Task.WhenAll(t1, t2);
        Console.WriteLine("  total {0} KB in ~{1} ms\n", sizes[0] + sizes[1], sw.ElapsedMilliseconds / 100 * 100);

        Task<int> slow = DownloadAsync("slow-server", 2000);
        Task first = await Task.WhenAny(slow, Task.Delay(500));
        Console.WriteLine("WhenAny timeout: " + (first == slow ? "completed" : "timed out after 500 ms") + "\n");

        try { await FailingAsync(); }
        catch (InvalidOperationException ex) { Console.WriteLine("Caught async exception: " + ex.Message + "\n"); }

        var cts = new CancellationTokenSource(350);       // cancel automatically after 350 ms
        Console.Write("Counting until cancelled: ");
        try { await CountAsync(cts.Token); }
        catch (OperationCanceledException) { Console.WriteLine("-> cancelled\n"); }

        string path = Path.Combine(Path.GetTempPath(), "nc_async_demo.txt");
        using (var w = new StreamWriter(path)) await w.WriteLineAsync("written asynchronously");
        using (var r = new StreamReader(path)) Console.WriteLine("Async file read: " + await r.ReadToEndAsync());
        File.Delete(path);

        // CPU-bound work is moved to the thread pool with Task.Run
        long sum = await Task.Run(() => { long s = 0; for (int i = 1; i <= 1000000; i++) s += i; return s; });
        Console.WriteLine("Task.Run CPU-bound sum = " + sum);
    }

    static void Main()
    {
        // C# 7.1+ allows 'static async Task Main()'; here we block once at the top.
        RunAsync().GetAwaiter().GetResult();
    }
}
