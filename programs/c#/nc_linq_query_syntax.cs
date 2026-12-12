// Course: CSC378 NET Centric Computing
// Unit 1: LINQ (Language Integrated Query) Fundamentals - query syntax
// SQL-like query expressions over in-memory collections: from/where/select,
// orderby, let, group by, join, projection to anonymous types, and deferred
// execution.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Collections.Generic;
using System.Linq;

class Student
{
    public int Id; public string Name; public string Program; public double Gpa; public int DeptId;
}
class Department { public int Id; public string Name; }

class LinqQuerySyntax
{
    static void Main()
    {
        var students = new List<Student>
        {
            new Student { Id = 1, Name = "Aayush", Program = "CSIT", Gpa = 3.6, DeptId = 1 },
            new Student { Id = 2, Name = "Binita", Program = "BIT",  Gpa = 3.9, DeptId = 1 },
            new Student { Id = 3, Name = "Chetan", Program = "CSIT", Gpa = 2.8, DeptId = 1 },
            new Student { Id = 4, Name = "Deepa",  Program = "BBA",  Gpa = 3.2, DeptId = 2 },
            new Student { Id = 5, Name = "Eshan",  Program = "CSIT", Gpa = 3.4, DeptId = 1 },
        };
        var departments = new List<Department>
        {
            new Department { Id = 1, Name = "Computer Science" },
            new Department { Id = 2, Name = "Management" },
        };

        // filter + sort + project
        var toppers = from s in students
                      where s.Gpa >= 3.3
                      orderby s.Gpa descending
                      select s.Name + " (" + s.Gpa + ")";
        Console.WriteLine("GPA >= 3.3: " + string.Join(", ", toppers));

        // let introduces a range variable; anonymous type projection
        var withGrade = from s in students
                        let grade = s.Gpa >= 3.6 ? "A" : s.Gpa >= 3.2 ? "B" : "C"
                        select new { s.Name, Grade = grade };
        Console.WriteLine("\nGrades:");
        foreach (var g in withGrade) Console.WriteLine("  {0,-7} {1}", g.Name, g.Grade);

        // group by
        var byProgram = from s in students
                        group s by s.Program into grp
                        orderby grp.Key
                        select new { Program = grp.Key, Count = grp.Count(), Avg = grp.Average(x => x.Gpa) };
        Console.WriteLine("\nBy program:");
        foreach (var g in byProgram)
            Console.WriteLine("  {0,-5} count={1} avgGpa={2:F2}", g.Program, g.Count, g.Avg);

        // inner join
        var joined = from s in students
                     join d in departments on s.DeptId equals d.Id
                     where s.Program != "CSIT"
                     select new { s.Name, Dept = d.Name };
        Console.WriteLine("\nJoin (non-CSIT students with department):");
        foreach (var j in joined) Console.WriteLine("  {0} - {1}", j.Name, j.Dept);

        // deferred execution: the query runs when enumerated, not when defined
        var numbers = new List<int> { 1, 2, 3 };
        var evens = from n in numbers where n % 2 == 0 select n;
        numbers.Add(4);
        Console.WriteLine("\nDeferred: evens after adding 4 = " + string.Join(",", evens));
        var snapshot = (from n in numbers select n * 10).ToList();   // ToList forces execution now
        numbers.Add(5);
        Console.WriteLine("ToList snapshot (5 added later not included) = " + string.Join(",", snapshot));
    }
}
