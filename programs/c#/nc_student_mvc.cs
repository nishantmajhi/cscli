// Course: CSC378 NET Centric Computing
// Unit 4: Creating ASP.NET Core MVC applications - Controllers, Actions, Views, Models
// A complete CRUD feature: a Student model with validation attributes, a
// repository injected through DI, and a StudentsController with GET/POST
// actions using model binding, ModelState validation and Post-Redirect-Get.
// Views: programs/razor/nc_student_mvc_*.cshtml -> Views/Students/{Index,Details,Create,Edit}.cshtml,
//        _layout -> Views/Shared/_Layout.cshtml, _viewimports -> Views/_ViewImports.cshtml
// Setup: dotnet new mvc -o College; copy this file into Models/ or Controllers/;
//        in Program.cs add: builder.Services.AddSingleton<IStudentRepository, InMemoryStudentRepository>();
// Run: dotnet run, browse /Students   (ASP.NET Core 6+)
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using Microsoft.AspNetCore.Mvc;

namespace College.Models
{
    public class Student
    {
        public int Id { get; set; }

        [Required(ErrorMessage = "Name is required")]
        [StringLength(50, MinimumLength = 2)]
        public string Name { get; set; } = "";

        [Required, EmailAddress]
        public string Email { get; set; } = "";

        [Required]
        [RegularExpression("CSIT|BIT|BCA", ErrorMessage = "Program must be CSIT, BIT or BCA")]
        public string Program { get; set; } = "CSIT";

        [Range(1, 8)]
        public int Semester { get; set; } = 1;

        [DataType(DataType.Date)]
        [Display(Name = "Date of Birth")]
        public DateTime DateOfBirth { get; set; } = new DateTime(2003, 1, 1);
    }

    public interface IStudentRepository
    {
        IEnumerable<Student> GetAll();
        Student? Get(int id);
        void Add(Student s);
        void Update(Student s);
        void Delete(int id);
    }

    // Registered as a singleton so data survives between requests (lab only; use EF Core for real data).
    public class InMemoryStudentRepository : IStudentRepository
    {
        private readonly List<Student> students = new()
        {
            new Student { Id = 1, Name = "Asha Shrestha", Email = "asha@example.com", Program = "CSIT", Semester = 6 },
            new Student { Id = 2, Name = "Bikash Rai", Email = "bikash@example.com", Program = "BIT", Semester = 4 },
        };
        private readonly object sync = new();

        public IEnumerable<Student> GetAll() { lock (sync) return students.ToList(); }
        public Student? Get(int id) { lock (sync) return students.FirstOrDefault(s => s.Id == id); }
        public void Add(Student s)
        {
            lock (sync) { s.Id = students.Count == 0 ? 1 : students.Max(x => x.Id) + 1; students.Add(s); }
        }
        public void Update(Student s)
        {
            lock (sync)
            {
                int i = students.FindIndex(x => x.Id == s.Id);
                if (i >= 0) students[i] = s;
            }
        }
        public void Delete(int id) { lock (sync) students.RemoveAll(s => s.Id == id); }
    }
}

namespace College.Controllers
{
    using College.Models;

    public class StudentsController : Controller
    {
        private readonly IStudentRepository repo;

        // Constructor injection: ASP.NET Core supplies the registered IStudentRepository
        public StudentsController(IStudentRepository repo) { this.repo = repo; }

        // GET /Students?search=asha
        public IActionResult Index(string? search)
        {
            var list = repo.GetAll();
            if (!string.IsNullOrWhiteSpace(search))
                list = list.Where(s => s.Name.Contains(search, StringComparison.OrdinalIgnoreCase));
            ViewData["Search"] = search;              // extra data for the view
            return View(list);                        // Views/Students/Index.cshtml
        }

        // GET /Students/Details/5   ({id} bound from the route)
        public IActionResult Details(int id)
        {
            var s = repo.Get(id);
            if (s == null) return NotFound();         // 404
            return View(s);
        }

        // GET /Students/Create - show empty form
        [HttpGet]
        public IActionResult Create() => View(new Student());

        // POST /Students/Create - form fields bound to Student by name
        [HttpPost]
        [ValidateAntiForgeryToken]                    // CSRF protection (token emitted by the form tag helper)
        public IActionResult Create([Bind("Name,Email,Program,Semester,DateOfBirth")] Student student)
        {
            // custom server-side rule in addition to the attributes
            if (student.DateOfBirth > DateTime.Today.AddYears(-15))
                ModelState.AddModelError(nameof(Student.DateOfBirth), "Student must be at least 15 years old");

            if (!ModelState.IsValid)
                return View(student);                 // redisplay form with error messages

            repo.Add(student);
            TempData["Message"] = $"Student {student.Name} created";  // survives the redirect
            return RedirectToAction(nameof(Index));   // Post-Redirect-Get avoids double submit
        }

        [HttpGet]
        public IActionResult Edit(int id)
        {
            var s = repo.Get(id);
            return s == null ? NotFound() : View(s);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult Edit(int id, Student student)
        {
            if (id != student.Id) return BadRequest();
            if (!ModelState.IsValid) return View(student);
            repo.Update(student);
            TempData["Message"] = "Changes saved";
            return RedirectToAction(nameof(Details), new { id });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult Delete(int id)
        {
            repo.Delete(id);
            TempData["Message"] = "Student deleted";
            return RedirectToAction(nameof(Index));
        }
    }
}
