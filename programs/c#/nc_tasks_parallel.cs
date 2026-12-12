// Course: CSC378 NET Centric Computing
// Unit 1: Asynchronous Programming - Tasks (Task Parallel Library)
// Creating tasks with Task.Run and Task.Factory, returning results, chaining
// with ContinueWith, Task.WaitAll, AggregateException, Parallel.For/ForEach
// and PLINQ (AsParallel) for data parallelism.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Concurrent;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

class TasksParallel
{
    static bool IsPrime(int n)
    {
        if (n < 2) return false;
        for (int d = 2; d * d <= n; d++) if (n % d == 0) return false;
        return true;
    }

    static void Main()
    {
        Task<int> countTask = Task.Run(() => Enumerable.Range(1, 100000).Count(IsPrime));
        Task<int> sumTask = Task.Factory.StartNew(() => Enumerable.Range(1, 100).Sum());
        Task.WaitAll(countTask, sumTask);
        Console.WriteLine("Primes below 100000: " + countTask.Result);
        Console.WriteLine("Sum 1..100        : " + sumTask.Result);

        // continuation runs when the antecedent finishes
        Task<string> chained = Task.Run(() => 21)
                                   .ContinueWith(t => t.Result * 2)
                                   .ContinueWith(t => "Answer is " + t.Result);
        Console.WriteLine("ContinueWith      : " + chained.Result);

        // exceptions from tasks arrive wrapped in AggregateException
        Task bad1 = Task.Run(() => { throw new ArgumentException("bad argument"); });
        Task bad2 = Task.Run(() => { throw new TimeoutException("too slow"); });
        try { Task.WaitAll(bad1, bad2); }
        catch (AggregateException ae)
        {
            foreach (Exception e in ae.InnerExceptions)
                Console.WriteLine("AggregateException inner: " + e.GetType().Name + " - " + e.Message);
        }

        // Parallel.For with a thread-safe total using Interlocked
        long total = 0;
        Parallel.For(1, 1001, i => Interlocked.Add(ref total, i));
        Console.WriteLine("Parallel.For sum 1..1000 = " + total);

        // Parallel.ForEach writing into a concurrent collection
        var squares = new ConcurrentBag<int>();
        Parallel.ForEach(Enumerable.Range(1, 10), n => squares.Add(n * n));
        Console.WriteLine("Parallel.ForEach squares (sorted): " + string.Join(",", squares.OrderBy(x => x)));

        // PLINQ
        int plinqCount = Enumerable.Range(1, 100000).AsParallel().Where(IsPrime).Count();
        Console.WriteLine("PLINQ prime count = " + plinqCount + "  (cores: " + Environment.ProcessorCount + ")");
    }
}
