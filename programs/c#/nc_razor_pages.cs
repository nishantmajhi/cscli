// Course: CSC378 NET Centric Computing
// Unit 4: Rendering HTML - Razor Pages (page-focused alternative to MVC controllers)
// The PageModel ("code-behind") for razor/nc_razor_pages.cshtml: OnGet loads data,
// [BindProperty] binds the posted form, OnPost validates and uses
// Post-Redirect-Get, a named handler (OnPostDelete) and TempData messages.
// Setup: dotnet new webapp -o College; save the view as Pages/Courses.cshtml and this
//        file as Pages/Courses.cshtml.cs; dotnet run; browse /Courses   (ASP.NET Core 6+)
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace College.Pages
{
    public class CourseInput
    {
        [Required, RegularExpression(@"CSC\d{3}", ErrorMessage = "Code looks like CSC378")]
        public string Code { get; set; } = "";

        [Required, StringLength(60, MinimumLength = 3)]
        public string Title { get; set; } = "";

        [Range(1, 4)]
        public int Credits { get; set; } = 3;
    }

    public class CoursesModel : PageModel
    {
        // static list = shared demo data; a real app injects a DbContext/repository in the constructor
        private static readonly List<CourseInput> courses = new()
        {
            new CourseInput { Code = "CSC378", Title = "NET Centric Computing", Credits = 3 },
            new CourseInput { Code = "CSC479", Title = "Game Technology", Credits = 3 },
        };

        public IReadOnlyList<CourseInput> Courses => courses;

        [BindProperty]                               // filled from the form on POST
        public CourseInput Input { get; set; } = new();

        [BindProperty(SupportsGet = true)]           // filled from ?search= on GET too
        public string? Search { get; set; }

        [TempData]                                   // survives one redirect
        public string? Message { get; set; }

        public IEnumerable<CourseInput> Filtered =>
            string.IsNullOrWhiteSpace(Search) ? courses
                : courses.Where(c => c.Title.Contains(Search, System.StringComparison.OrdinalIgnoreCase));

        public void OnGet() { }                      // GET /Courses  (nothing extra to load here)

        public IActionResult OnPost()                // POST /Courses
        {
            if (courses.Any(c => c.Code == Input.Code))
                ModelState.AddModelError("Input.Code", "That course already exists");
            if (!ModelState.IsValid)
                return Page();                       // show the form again with errors
            courses.Add(Input);
            Message = $"Added {Input.Code}";
            return RedirectToPage();                 // PRG: a refresh will not re-submit
        }

        public IActionResult OnPostDelete(string code)   // POST /Courses?handler=Delete
        {
            courses.RemoveAll(c => c.Code == code);
            Message = $"Deleted {code}";
            return RedirectToPage();
        }
    }
}
