// Course: CSC378 NET Centric Computing
// Unit 4: Rendering HTML with Views - Razor Syntax
// Controller and view model for the Razor syntax tour in
// programs/razor/nc_razor_syntax.cshtml (-> Views/Razor/Index.cshtml), and a
// partial view programs/razor/nc_razor_syntax_partial.cshtml (-> Views/Shared/_CourseCard.cshtml).
// Setup: dotnet new mvc; add this file under Controllers/; browse /Razor
// (ASP.NET Core 6+)
using System;
using System.Collections.Generic;
using Microsoft.AspNetCore.Mvc;

namespace College.Models
{
    public class Course
    {
        public string Code { get; set; } = "";
        public string Title { get; set; } = "";
        public int Credits { get; set; }
        public bool IsElective { get; set; }
    }

    public class RazorDemoViewModel
    {
        public string StudentName { get; set; } = "";
        public int Semester { get; set; }
        public List<Course> Courses { get; set; } = new();
        public string? Comment { get; set; }
    }
}

namespace College.Controllers
{
    using College.Models;

    public class RazorController : Controller
    {
        public IActionResult Index()
        {
            var vm = new RazorDemoViewModel
            {
                StudentName = "Asha",
                Semester = 6,
                Comment = "<script>alert('encoded, not executed')</script>",
                Courses = new()
                {
                    new Course { Code = "CSC378", Title = "NET Centric Computing", Credits = 3 },
                    new Course { Code = "CSC367", Title = "Simulation and Modeling", Credits = 3 },
                    new Course { Code = "CSC479", Title = "Game Technology", Credits = 3, IsElective = true },
                }
            };
            return View(vm);
        }
    }
}
