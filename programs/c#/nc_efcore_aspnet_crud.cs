// Course: CSC378 NET Centric Computing
// Unit 5: Adding EF Core to an application - provider, data model, data context, CRUD in ASP.NET Core
// The DbContext is registered with AddDbContext (scoped: one per request) and
// injected into an API controller that creates, reads, updates and deletes
// records asynchronously (ToListAsync, FindAsync, SaveChangesAsync).
// Setup: dotnet new web -o EfWeb; cd EfWeb; dotnet add package Microsoft.EntityFrameworkCore.Sqlite;
//        replace Program.cs with this file; dotnet run   (ASP.NET Core 6+; package version = your .NET version)
// Try: curl /api/students ; curl -X POST -H "Content-Type: application/json" -d '{"name":"Hari","marks":72}' /api/students
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();

// Choosing the database provider:
//   SQLite (file, no server):  options.UseSqlite("Data Source=college_web.db")
//   SQL Server:                 options.UseSqlServer("Server=(localdb)\\MSSQLLocalDB;Database=CollegeWeb;Trusted_Connection=True;TrustServerCertificate=True")
//                               (package Microsoft.EntityFrameworkCore.SqlServer; put the string in appsettings.json
//                                and read it with builder.Configuration.GetConnectionString("CollegeDb"))
builder.Services.AddDbContext<CollegeContext>(options => options.UseSqlite("Data Source=college_web.db"));

var app = builder.Build();

// create the database and seed it (migrations are the production way: dotnet ef migrations add Init)
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<CollegeContext>();
    db.Database.EnsureCreated();
    if (!db.Students.Any())
    {
        db.Students.AddRange(new Student { Name = "Asha", Marks = 78 }, new Student { Name = "Bikash", Marks = 64 });
        db.SaveChanges();
    }
}

app.MapControllers();
app.Run();

// ---------- model and context ----------
public class Student
{
    public int Id { get; set; }
    [Required, StringLength(50)] public string Name { get; set; } = "";
    [Range(0, 100)] public int Marks { get; set; }
}

public class CollegeContext : DbContext
{
    public CollegeContext(DbContextOptions<CollegeContext> options) : base(options) { }
    public DbSet<Student> Students => Set<Student>();
}

// ---------- controller: the context arrives through constructor injection ----------
[ApiController]
[Route("api/students")]
public class StudentsController : ControllerBase
{
    private readonly CollegeContext db;
    public StudentsController(CollegeContext db) => this.db = db;

    // READ all (with optional filter and sort done by the database)
    [HttpGet]
    public async Task<List<Student>> GetAll(int minMarks = 0) =>
        await db.Students.AsNoTracking()
                         .Where(s => s.Marks >= minMarks)
                         .OrderByDescending(s => s.Marks)
                         .ToListAsync();

    // READ one
    [HttpGet("{id:int}")]
    public async Task<ActionResult<Student>> Get(int id) =>
        await db.Students.FindAsync(id) is Student s ? s : NotFound();

    // CREATE
    [HttpPost]
    public async Task<ActionResult<Student>> Create(Student student)
    {
        db.Students.Add(student);
        await db.SaveChangesAsync();                       // INSERT; the new Id is filled in
        return CreatedAtAction(nameof(Get), new { id = student.Id }, student);
    }

    // UPDATE
    [HttpPut("{id:int}")]
    public async Task<IActionResult> Update(int id, Student input)
    {
        var student = await db.Students.FindAsync(id);
        if (student == null) return NotFound();
        student.Name = input.Name;                         // change tracking notices the edits
        student.Marks = input.Marks;
        await db.SaveChangesAsync();                       // UPDATE ... WHERE Id = @id
        return NoContent();
    }

    // DELETE
    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        var student = await db.Students.FindAsync(id);
        if (student == null) return NotFound();
        db.Students.Remove(student);
        await db.SaveChangesAsync();
        return NoContent();
    }
}
