// Course: CSC378 NET Centric Computing
// Unit 3: MVC Pattern (framework-free illustration)
// Model, View and Controller as separate classes plus a tiny "router" that
// maps URL-like paths to controller actions - the same ideas ASP.NET Core MVC
// automates (routing, action results, views receiving a model).
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Collections.Generic;
using System.Linq;

// ---------- Model: data + business rules, knows nothing about UI ----------
class Book
{
    public int Id { get; set; }
    public string Title { get; set; }
    public decimal Price { get; set; }
}

class BookRepository
{
    private readonly List<Book> books = new List<Book>
    {
        new Book { Id = 1, Title = "ASP.NET Core in Action", Price = 3500 },
        new Book { Id = 2, Title = "C# 8.0 and .NET Core 3.0", Price = 4200 },
    };
    public IEnumerable<Book> All() { return books; }
    public Book Find(int id) { return books.FirstOrDefault(b => b.Id == id); }
    public void Add(Book b) { b.Id = books.Max(x => x.Id) + 1; books.Add(b); }
}

// ---------- View: turns a model into output (here plain text, normally HTML) ----------
static class Views
{
    public static string BookList(IEnumerable<Book> model)
    {
        return "<ul>\n" + string.Join("\n", model.Select(b => "  <li>" + b.Id + ". " + b.Title + "</li>")) + "\n</ul>";
    }
    public static string BookDetails(Book model)
    {
        return "<h1>" + model.Title + "</h1>\n<p>Price: Rs. " + model.Price + "</p>";
    }
    public static string NotFound(string what) { return "404 Not Found: " + what; }
}

// ---------- Controller: handles input, talks to the model, chooses a view ----------
class BooksController
{
    private readonly BookRepository repo;
    public BooksController(BookRepository repo) { this.repo = repo; }

    public string Index() { return Views.BookList(repo.All()); }

    public string Details(int id)
    {
        Book b = repo.Find(id);
        return b == null ? Views.NotFound("book " + id) : Views.BookDetails(b);
    }

    public string Create(string title, decimal price)
    {
        if (string.IsNullOrWhiteSpace(title)) return "400 Bad Request: title required";
        repo.Add(new Book { Title = title, Price = price });
        return "302 Redirect -> /books/index";
    }
}

class MvcPattern
{
    // Router: "/{controller}/{action}/{id?}" like the default ASP.NET Core route
    static string Dispatch(BooksController c, string url, Dictionary<string, string> form = null)
    {
        string[] seg = url.Trim('/').Split('/');
        string action = seg.Length > 1 ? seg[1].ToLower() : "index";
        switch (action)
        {
            case "index": return c.Index();
            case "details": return c.Details(int.Parse(seg[2]));
            case "create": return c.Create(form["title"], decimal.Parse(form["price"]));
            default: return Views.NotFound(url);
        }
    }

    static void Main()
    {
        var controller = new BooksController(new BookRepository());
        string[] requests = { "/books", "/books/details/2", "/books/details/9" };
        foreach (string url in requests)
            Console.WriteLine("GET " + url + "\n" + Dispatch(controller, url) + "\n");

        var form = new Dictionary<string, string> { { "title", "Learning ASP.NET Core" }, { "price", "2800" } };
        Console.WriteLine("POST /books/create\n" + Dispatch(controller, "/books/create", form) + "\n");
        Console.WriteLine("GET /books\n" + Dispatch(controller, "/books"));
    }
}
