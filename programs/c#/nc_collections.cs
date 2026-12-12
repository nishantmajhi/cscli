// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Collections
// The main generic collections in System.Collections.Generic: List<T>,
// Dictionary<K,V>, HashSet<T>, Queue<T>, Stack<T>, SortedDictionary,
// LinkedList<T>, plus the old non-generic ArrayList (and why generics replaced it).
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Collections;
using System.Collections.Generic;

class Collections
{
    static void Main()
    {
        // List<T>: resizable array
        var list = new List<int> { 5, 3, 8 };
        list.Add(1); list.Insert(0, 10); list.Remove(3);
        list.Sort();
        Console.WriteLine("List<int>        : " + string.Join(", ", list) + " (Count " + list.Count + ")");
        Console.WriteLine("Contains(8)      : " + list.Contains(8));

        // Dictionary<K,V>: hash table of key/value pairs
        var phone = new Dictionary<string, string>
        {
            ["Ram"] = "9841000001",
            ["Sita"] = "9851000002"
        };
        phone.Add("Hari", "9801000003");
        phone["Ram"] = "9841999999";          // update
        string num;
        if (phone.TryGetValue("Sita", out num)) Console.WriteLine("Sita's number    : " + num);
        foreach (KeyValuePair<string, string> kv in phone)
            Console.WriteLine("  {0,-5} -> {1}", kv.Key, kv.Value);

        // Word frequency with a SortedDictionary (keys kept in order)
        var freq = new SortedDictionary<string, int>();
        foreach (string w in "to be or not to be".Split(' '))
            freq[w] = freq.ContainsKey(w) ? freq[w] + 1 : 1;
        Console.Write("Word frequency   : ");
        foreach (var kv in freq) Console.Write(kv.Key + "=" + kv.Value + " ");
        Console.WriteLine();

        // HashSet<T>: unique items, set operations
        var a = new HashSet<int> { 1, 2, 3, 4 };
        var b = new HashSet<int> { 3, 4, 5 };
        Console.WriteLine("HashSet Add(2) again returns " + a.Add(2));
        a.IntersectWith(b);
        Console.WriteLine("Intersection     : " + string.Join(", ", a));

        // Queue<T> (FIFO) and Stack<T> (LIFO)
        var q = new Queue<string>();
        q.Enqueue("first"); q.Enqueue("second"); q.Enqueue("third");
        Console.WriteLine("Queue Dequeue    : " + q.Dequeue() + ", Peek: " + q.Peek());
        var st = new Stack<char>();
        foreach (char c in "abc") st.Push(c);
        Console.Write("Stack Pop order  : ");
        while (st.Count > 0) Console.Write(st.Pop());
        Console.WriteLine();

        // LinkedList<T>
        var ll = new LinkedList<string>();
        ll.AddLast("B"); ll.AddFirst("A"); ll.AddLast("D");
        ll.AddBefore(ll.Last, "C");
        Console.WriteLine("LinkedList       : " + string.Join(" <-> ", ll));

        // Non-generic ArrayList stores object: boxing and casts needed, not type safe
        var al = new ArrayList { 1, "two", 3.0 };
        int first = (int)al[0];
        Console.WriteLine("ArrayList        : " + al.Count + " mixed items, first=" + first);
    }
}
