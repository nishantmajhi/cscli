// Course: CSC378 NET Centric Computing
// Unit 1: Asynchronous Programming - threads and synchronization
// Creating threads with Thread/ParameterizedThreadStart, Join, background
// threads, a race condition and its fix with lock, Monitor.Wait/Pulse for a
// producer-consumer queue, and the ThreadPool.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Collections.Generic;
using System.Threading;

class Threading
{
    static int unsafeCounter, safeCounter;
    static readonly object counterLock = new object();

    static void Work(object name)
    {
        for (int i = 1; i <= 3; i++)
        {
            Console.WriteLine("  {0} step {1} (thread {2})", name, i, Thread.CurrentThread.ManagedThreadId);
            Thread.Sleep(20);
        }
    }

    static void Increment()
    {
        for (int i = 0; i < 100000; i++)
        {
            unsafeCounter++;                        // read-modify-write: not atomic
            lock (counterLock) { safeCounter++; }   // only one thread inside at a time
        }
    }

    // bounded producer-consumer using Monitor
    static readonly Queue<int> buffer = new Queue<int>();
    const int Capacity = 2;

    static void Producer()
    {
        for (int i = 1; i <= 5; i++)
        {
            lock (buffer)
            {
                while (buffer.Count == Capacity) Monitor.Wait(buffer);   // releases lock while waiting
                buffer.Enqueue(i);
                Console.WriteLine("  produced " + i);
                Monitor.PulseAll(buffer);
            }
        }
    }

    static void Consumer()
    {
        for (int i = 1; i <= 5; i++)
        {
            lock (buffer)
            {
                while (buffer.Count == 0) Monitor.Wait(buffer);
                Console.WriteLine("  consumed " + buffer.Dequeue());
                Monitor.PulseAll(buffer);
            }
        }
    }

    static void Main()
    {
        Console.WriteLine("Two worker threads:");
        Thread t1 = new Thread(Work) { Name = "A" };
        Thread t2 = new Thread(new ParameterizedThreadStart(Work));
        t1.Start("Worker-A"); t2.Start("Worker-B");
        t1.Join(); t2.Join();                       // wait for both to finish

        Console.WriteLine("\nRace condition with 4 threads x 100000 increments:");
        var threads = new Thread[4];
        for (int i = 0; i < threads.Length; i++) { threads[i] = new Thread(Increment); threads[i].Start(); }
        foreach (Thread t in threads) t.Join();
        Console.WriteLine("  without lock: " + unsafeCounter + " (often less than 400000)");
        Console.WriteLine("  with lock   : " + safeCounter);

        Console.WriteLine("\nProducer-consumer (buffer capacity 2):");
        Thread p = new Thread(Producer), c = new Thread(Consumer);
        p.Start(); c.Start(); p.Join(); c.Join();

        Console.WriteLine("\nThreadPool work item:");
        var done = new ManualResetEvent(false);
        ThreadPool.QueueUserWorkItem(_ =>
        {
            Console.WriteLine("  running on pool thread, IsThreadPoolThread=" + Thread.CurrentThread.IsThreadPoolThread);
            done.Set();
        });
        done.WaitOne();

        Thread bg = new Thread(() => Thread.Sleep(10000)) { IsBackground = true };
        bg.Start();
        Console.WriteLine("Background thread does not keep the process alive. Done.");
    }
}
