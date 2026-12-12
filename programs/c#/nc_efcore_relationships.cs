// Course: CSC378 NET Centric Computing
// Unit 5: EF Core - relationships, querying related data and saving data
// One-to-many (Department -> Students) and many-to-many (Students <-> Courses)
// navigation properties, fluent configuration, eager loading with Include /
// ThenInclude, projection with Select, grouping, and saving a whole object graph.
// Setup: dotnet new console; dotnet add package Microsoft.EntityFrameworkCore.Sqlite; dotnet run
// (EF Core 6+; uses the SQLite file college_rel.db and EnsureCreated, so no server is needed)
using System;
using System.Collections.Generic;
using System.Linq;
using Microsoft.EntityFrameworkCore;

public class Department
{
    public int DepartmentId { get; set; }
    public string Name { get; set; } = "";
    public List<Student> Students { get; set; } = new();       // one-to-many: collection navigation
}

public class Student
{
    public int StudentId { get; set; }
    public string Name { get; set; } = "";
    public int DepartmentId { get; set; }                      // foreign key
    public Department? Department { get; set; }                // reference navigation
    public List<Course> Courses { get; set; } = new();         // many-to-many (EF Core 5+ join table)
}

public class Course
{
    public int CourseId { get; set; }
    public string Code { get; set; } = "";
    public string Title { get; set; } = "";
    public List<Student> Students { get; set; } = new();
}

public class CollegeContext : DbContext
{
    public DbSet<Department> Departments => Set<Department>();
    public DbSet<Student> Students => Set<Student>();
    public DbSet<Course> Courses => Set<Course>();

    protected override void OnConfiguring(DbContextOptionsBuilder o)
        => o.UseSqlite("Data Source=college_rel.db")
            .LogTo(Console.WriteLine, Microsoft.Extensions.Logging.LogLevel.Warning);

    protected override void OnModelCreating(ModelBuilder mb)
    {
        mb.Entity<Student>()
          .HasOne(s => s.Department)
          .WithMany(d => d.Students)
          .HasForeignKey(s => s.DepartmentId)
          .OnDelete(DeleteBehavior.Cascade);
        mb.Entity<Course>().HasIndex(c => c.Code).IsUnique();
        mb.Entity<Student>().HasMany(s => s.Courses).WithMany(c => c.Students);
    }
}

class Program
{
    static void Main()
    {
        using (var db = new CollegeContext())
        {
            db.Database.EnsureDeleted();
            db.Database.EnsureCreated();

            var ncc = new Course { Code = "CSC378", Title = "NET Centric Computing" };
            var game = new Course { Code = "CSC479", Title = "Game Technology" };
            var cs = new Department
            {
                Name = "Computer Science",
                Students =
                {
                    new Student { Name = "Asha", Courses = { ncc, game } },
                    new Student { Name = "Bikash", Courses = { ncc } }
                }
            };
            var mgmt = new Department { Name = "Management", Students = { new Student { Name = "Chandani" } } };
            db.Departments.AddRange(cs, mgmt);               // whole graph inserted, keys fixed up
            Console.WriteLine($"Saved {db.SaveChanges()} rows");
        }

        using (var db = new CollegeContext())
        {
            // Eager loading: JOINs generated for the Include paths
            var depts = db.Departments
                          .Include(d => d.Students)
                          .ThenInclude(s => s.Courses)
                          .OrderBy(d => d.Name)
                          .AsSplitQuery()          // one SQL query per collection instead of one huge JOIN
                          .ToList();
            foreach (var d in depts)
            {
                Console.WriteLine(d.Name);
                foreach (var s in d.Students)
                    Console.WriteLine($"  {s.Name}: {string.Join(", ", s.Courses.Select(c => c.Code))}");
            }

            // Projection: only the needed columns are selected
            var enrolment = db.Courses
                .Select(c => new { c.Code, Count = c.Students.Count })
                .ToList();
            foreach (var e in enrolment) Console.WriteLine($"{e.Code} has {e.Count} student(s)");

            // Filter through a navigation property
            var nccStudents = db.Students
                .Where(s => s.Courses.Any(c => c.Code == "CSC378"))
                .Select(s => s.Name + " (" + s.Department!.Name + ")")
                .ToList();
            Console.WriteLine("Taking CSC378: " + string.Join(", ", nccStudents));

            // Update a relationship: move Bikash to Management
            var bikash = db.Students.Single(s => s.Name == "Bikash");
            bikash.DepartmentId = db.Departments.Single(d => d.Name == "Management").DepartmentId;
            db.SaveChanges();

            // Cascade delete: removing a department removes its students
            db.Departments.Remove(db.Departments.Single(d => d.Name == "Computer Science"));
            db.SaveChanges();
            Console.WriteLine($"Students left after cascade delete: {db.Students.Count()}");
        }
    }
}
