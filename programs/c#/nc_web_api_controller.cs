// Course: CSC378 NET Centric Computing
// Unit 4: Web API Applications - API Controllers, JSON
// A RESTful CRUD API for books: [ApiController] (automatic 400 on invalid
// models, binding inference), ActionResult<T>, correct status codes (200, 201
// + Location header, 204, 400, 404), JSON serialization options, async actions,
// and CORS so a SPA (Angular/React) on another origin can call it.
// Setup: dotnet new webapi -o BooksApi; replace Program.cs with this file; dotnet run
// Try: curl -k https://localhost:5001/api/books ; curl -k -X POST -H "Content-Type: application/json"
//      -d '{"title":"ASP.NET Core in Action","author":"Andrew Lock","price":3500}' https://localhost:5001/api/books
// (ASP.NET Core 6+; the port is printed by dotnet run / set in Properties/launchSettings.json)
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.ComponentModel.DataAnnotations;
using System.Text.Json;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers()
    .AddJsonOptions(o => o.JsonSerializerOptions.PropertyNamingPolicy = JsonNamingPolicy.CamelCase);
builder.Services.AddSingleton<BookStore>();
builder.Services.AddCors(o => o.AddPolicy("spa", p =>
    p.WithOrigins("http://localhost:4200", "http://localhost:3000")   // Angular / React dev servers
     .AllowAnyHeader().AllowAnyMethod()));

var app = builder.Build();
app.UseHttpsRedirection();
app.UseCors("spa");
app.MapControllers();
app.Run();

public class Book
{
    public int Id { get; set; }
    [Required, StringLength(100)] public string Title { get; set; } = "";
    [Required] public string Author { get; set; } = "";
    [Range(0, 100000)] public decimal Price { get; set; }
}

public class BookStore
{
    private readonly ConcurrentDictionary<int, Book> books = new();
    private int nextId = 0;
    public BookStore()
    {
        Add(new Book { Title = "C# 8.0 and .NET Core 3.0", Author = "Mark J. Price", Price = 4200 });
    }
    public IEnumerable<Book> All() => books.Values.OrderBy(b => b.Id);
    public Book? Get(int id) => books.TryGetValue(id, out var b) ? b : null;
    public Book Add(Book b) { b.Id = Interlocked.Increment(ref nextId); books[b.Id] = b; return b; }
    public bool Replace(Book b) { if (!books.ContainsKey(b.Id)) return false; books[b.Id] = b; return true; }
    public bool Remove(int id) => books.TryRemove(id, out _);
}

[ApiController]
[Route("api/[controller]")]                     // -> api/books
[Produces("application/json")]
public class BooksController : ControllerBase  // ControllerBase: no view support needed for APIs
{
    private readonly BookStore store;
    public BooksController(BookStore store) { this.store = store; }

    // GET api/books?author=price
    [HttpGet]
    public ActionResult<IEnumerable<Book>> GetAll([FromQuery] string? author)
    {
        var result = store.All();
        if (!string.IsNullOrEmpty(author))
            result = result.Where(b => b.Author.Contains(author, StringComparison.OrdinalIgnoreCase));
        return Ok(result);                       // 200 + JSON array
    }

    // GET api/books/1
    [HttpGet("{id:int}")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<Book>> Get(int id)
    {
        await Task.Delay(10);                    // stands in for an async database call
        var book = store.Get(id);
        if (book == null) return NotFound();     // 404
        return book;                             // implicit 200 thanks to ActionResult<T>
    }

    // POST api/books   (body is JSON; [FromBody] inferred by [ApiController])
    [HttpPost]
    public ActionResult<Book> Create(Book book)
    {
        // invalid models never reach here: [ApiController] returns 400 ValidationProblem
        var created = store.Add(book);
        return CreatedAtAction(nameof(Get), new { id = created.Id }, created);   // 201 + Location
    }

    // PUT api/books/1  (replace whole resource)
    [HttpPut("{id:int}")]
    public IActionResult Update(int id, Book book)
    {
        if (id != book.Id) return BadRequest("Id in URL and body differ");       // 400
        return store.Replace(book) ? NoContent() : NotFound();                   // 204 / 404
    }

    // DELETE api/books/1
    [HttpDelete("{id:int}")]
    public IActionResult Delete(int id) => store.Remove(id) ? NoContent() : NotFound();
}
