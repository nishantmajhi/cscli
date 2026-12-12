// Course: CSC378 NET Centric Computing
// Unit 1: LINQ Fundamentals - method (fluent) syntax with lambda expressions
// Where, Select, OrderBy/ThenBy, First/FirstOrDefault, Any/All, Count, Sum,
// Average, Min, Max, Distinct, Skip/Take (paging), GroupBy, Join, SelectMany,
// Aggregate, ToDictionary and a custom extension method.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Collections.Generic;
using System.Linq;

class Product { public string Name; public string Category; public decimal Price; public int Stock; }

static class MyExtensions
{
    // extension method: LINQ operators themselves are written this way
    public static IEnumerable<T> EveryOther<T>(this IEnumerable<T> source)
    {
        int i = 0;
        foreach (T item in source)
            if (i++ % 2 == 0) yield return item;
    }
}

class LinqMethodSyntax
{
    static void Main()
    {
        var products = new List<Product>
        {
            new Product { Name = "Laptop",   Category = "Electronics", Price = 95000, Stock = 5 },
            new Product { Name = "Mouse",    Category = "Electronics", Price = 800,   Stock = 50 },
            new Product { Name = "Desk",     Category = "Furniture",   Price = 12000, Stock = 0 },
            new Product { Name = "Chair",    Category = "Furniture",   Price = 7000,  Stock = 12 },
            new Product { Name = "Notebook", Category = "Stationery",  Price = 120,   Stock = 300 },
            new Product { Name = "Monitor",  Category = "Electronics", Price = 22000, Stock = 7 },
        };

        var inStock = products.Where(p => p.Stock > 0)
                              .OrderBy(p => p.Category).ThenByDescending(p => p.Price)
                              .Select(p => p.Category + "/" + p.Name);
        Console.WriteLine("In stock      : " + string.Join(", ", inStock));

        Console.WriteLine("First > 10000 : " + products.First(p => p.Price > 10000).Name);
        var none = products.FirstOrDefault(p => p.Price > 1000000);
        Console.WriteLine("FirstOrDefault(none) is null: " + (none == null));
        Console.WriteLine("Any out of stock: " + products.Any(p => p.Stock == 0) +
                          ", All price > 100: " + products.All(p => p.Price > 100));
        Console.WriteLine("Count={0} Sum={1} Avg={2:F2} Min={3} Max={4}",
            products.Count(), products.Sum(p => p.Price), products.Average(p => p.Price),
            products.Min(p => p.Price), products.Max(p => p.Price));
        Console.WriteLine("Distinct categories: " + string.Join(", ", products.Select(p => p.Category).Distinct()));

        // paging: page 2 with page size 2
        var page2 = products.OrderBy(p => p.Name).Skip(2).Take(2).Select(p => p.Name);
        Console.WriteLine("Page 2 (size 2): " + string.Join(", ", page2));

        Console.WriteLine("Stock value by category:");
        foreach (var g in products.GroupBy(p => p.Category))
            Console.WriteLine("  {0,-12} {1,10:N0}", g.Key, g.Sum(p => p.Price * p.Stock));

        var orders = new[] { new { Product = "Mouse", Qty = 3 }, new { Product = "Chair", Qty = 2 } };
        var bills = orders.Join(products, o => o.Product, p => p.Name,
                                (o, p) => new { o.Product, Total = o.Qty * p.Price });
        foreach (var b in bills) Console.WriteLine("Bill: {0} = {1}", b.Product, b.Total);

        var sentences = new[] { "linq is neat", "lambdas are short" };
        Console.WriteLine("SelectMany words: " + string.Join("|", sentences.SelectMany(s => s.Split(' '))));
        Console.WriteLine("Aggregate 5!    : " + Enumerable.Range(1, 5).Aggregate((acc, n) => acc * n));
        var priceOf = products.ToDictionary(p => p.Name, p => p.Price);
        Console.WriteLine("ToDictionary[\"Desk\"] = " + priceOf["Desk"]);
        Console.WriteLine("EveryOther ext  : " + string.Join(",", Enumerable.Range(1, 9).EveryOther()));
    }
}
