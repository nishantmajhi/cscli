// Course: CSC378 NET Centric Computing
// Unit 5: Entity Framework (EF) Core - ORM, provider, data model, DbContext, CRUD
// A console app: entity class, DbContext with DbSet, choosing the SQL Server
// provider (SQLite shown as alternative), migrations, then Create/Read/
// Update/Delete with LINQ and SaveChanges.
// Setup: dotnet new console; dotnet add package Microsoft.EntityFrameworkCore.SqlServer
//        dotnet add package Microsoft.EntityFrameworkCore.Design; dotnet tool install -g dotnet-ef
// Migrations: dotnet ef migrations add InitialCreate; dotnet ef database update; then dotnet run
// (.NET 6+ / EF Core 6+; package versions must match the SDK, e.g. --version 8.0.11 on .NET 8)
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using Microsoft.EntityFrameworkCore;

// ---------- data model (entity) ----------
public class Student
{
    public int Id { get; set; }                       // primary key by convention (Id / StudentId)

    [Required, MaxLength(50)]
    public string Name { get; set; } = "";

    [MaxLength(20)]
    public string Program { get; set; } = "CSIT";

    [Range(0, 100)]
    public int Marks { get; set; }

    public DateTime EnrolledOn { get; set; } = DateTime.Today;
}

// ---------- data context: a session with the database ----------
public class CollegeContext : DbContext
{
    public DbSet<Student> Students => Set<Student>();  // becomes the Students table

    protected override void OnConfiguring(DbContextOptionsBuilder options)
    {
        // In ASP.NET Core this is done in Program.cs with AddDbContext and a
        // connection string from appsettings.json (see nc_aspnet_program_startup.cs).
        options.UseSqlServer(
            "Server=(localdb)\\MSSQLLocalDB;Database=CollegeEf;Trusted_Connection=True;TrustServerCertificate=True");
        // options.UseSqlite("Data Source=college.db");  // other provider: Microsoft.EntityFrameworkCore.Sqlite
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        // Fluent API: same kind of configuration as attributes, but kept in one place
        modelBuilder.Entity<Student>().HasIndex(s => s.Name);
        modelBuilder.Entity<Student>().HasData(          // seed data, inserted by the migration
            new Student { Id = 1, Name = "Seed Student", Program = "CSIT", Marks = 50, EnrolledOn = new DateTime(2024, 1, 1) });
    }
}

class Program
{
    static void Main()
    {
        using var db = new CollegeContext();
        // db.Database.EnsureCreated();   // quick alternative to migrations for experiments

        // CREATE
        db.Students.Add(new Student { Name = "Asha", Marks = 78 });
        db.Students.AddRange(
            new Student { Name = "Bikash", Program = "BIT", Marks = 64 },
            new Student { Name = "Chandani", Marks = 91 });
        int added = db.SaveChanges();                      // one INSERT per entity, in a transaction
        Console.WriteLine($"Inserted {added} students");

        // READ
        List<Student> csit = db.Students
            .Where(s => s.Program == "CSIT")
            .OrderByDescending(s => s.Marks)
            .ToList();                                     // SQL runs here
        foreach (var s in csit) Console.WriteLine($"  {s.Id,3} {s.Name,-10} {s.Marks}");

        Student? found = db.Students.Find(2);              // by primary key
        Student? asha = db.Students.FirstOrDefault(s => s.Name == "Asha");
        Console.WriteLine($"Find(2) -> {found?.Name}; average marks {db.Students.Average(s => s.Marks):F1}");

        // read-only query without change tracking
        int count = db.Students.AsNoTracking().Count(s => s.Marks >= 75);
        Console.WriteLine($"Students with marks >= 75: {count}");

        // UPDATE: modify a tracked entity, EF detects the change
        if (asha != null)
        {
            asha.Marks = 85;
            db.SaveChanges();                              // UPDATE Students SET Marks = 85 WHERE Id = ...
            Console.WriteLine($"Updated {asha.Name} to {asha.Marks}");
        }

        // DELETE
        var toDelete = db.Students.FirstOrDefault(s => s.Name == "Bikash");
        if (toDelete != null)
        {
            db.Students.Remove(toDelete);
            db.SaveChanges();
            Console.WriteLine("Deleted Bikash");
        }

        // Raw SQL with a parameter (interpolated -> parameterized, safe)
        string program = "CSIT";
        var viaSql = db.Students.FromSqlInterpolated($"SELECT * FROM Students WHERE Program = {program}").ToList();
        Console.WriteLine($"FromSqlInterpolated returned {viaSql.Count} rows");
    }
}
