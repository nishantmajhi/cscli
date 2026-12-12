// Course: CSC378 NET Centric Computing
// Unit 4: Models: Binding and Validations
// Where model binding gets values ([FromRoute], [FromQuery], [FromForm],
// [FromBody], [FromHeader], [FromServices]), binding complex types and
// collections, built-in validation attributes, a custom ValidationAttribute,
// IValidatableObject for cross-field rules, and checking ModelState.
// Setup: dotnet new mvc; add this file under Controllers/; dotnet run
// Try: GET /binding/route/5?sort=name, POST /binding/register (form), POST /binding/json (JSON body)
// (ASP.NET Core 6+)
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Logging;

namespace College.Models
{
    // custom validation attribute: reusable rule
    public class NotWeekendAttribute : ValidationAttribute
    {
        protected override ValidationResult? IsValid(object? value, ValidationContext context)
        {
            if (value is DateTime d && (d.DayOfWeek == DayOfWeek.Saturday))
                return new ValidationResult(ErrorMessage ?? "Saturday is a holiday");
            return ValidationResult.Success;
        }
    }

    public class Registration : IValidatableObject
    {
        [Required, StringLength(40)]
        public string FullName { get; set; } = "";

        [Required, EmailAddress]
        public string Email { get; set; } = "";

        [Required, DataType(DataType.Password), MinLength(8)]
        public string Password { get; set; } = "";

        [Compare(nameof(Password), ErrorMessage = "Passwords do not match")]
        public string ConfirmPassword { get; set; } = "";

        [Range(16, 60)]
        public int Age { get; set; }

        [Phone]
        public string? Phone { get; set; }

        [Url]
        public string? Website { get; set; }

        [NotWeekend(ErrorMessage = "Exams are not held on Saturday")]
        public DateTime ExamDate { get; set; }

        public List<string> Courses { get; set; } = new();   // binds Courses[0], Courses[1] or repeated keys

        public Address Address { get; set; } = new();          // nested: Address.City in the form

        // cross-field validation, runs after attribute validation succeeds
        public IEnumerable<ValidationResult> Validate(ValidationContext ctx)
        {
            if (Courses.Count > 6)
                yield return new ValidationResult("At most 6 courses", new[] { nameof(Courses) });
            if (Age < 18 && Courses.Contains("CSC378"))
                yield return new ValidationResult("CSC378 needs age 18+", new[] { nameof(Age) });
        }
    }

    public class Address
    {
        [Required] public string City { get; set; } = "";
        public string? Ward { get; set; }
    }
}

namespace College.Controllers
{
    using College.Models;

    [Route("binding")]
    public class BindingController : Controller
    {
        // GET /binding/route/5?sort=name   with header X-Client: mobile
        [HttpGet("route/{id:int}")]
        public IActionResult Sources(
            [FromRoute] int id,
            [FromQuery] string sort = "id",
            [FromHeader(Name = "X-Client")] string? client = null,
            [FromServices] ILogger<BindingController>? logger = null)
        {
            logger?.LogInformation("Binding demo called");
            return Content($"id={id} (route), sort={sort} (query), client={client ?? "none"} (header)");
        }

        // POST /binding/register   Content-Type: application/x-www-form-urlencoded
        // FullName=Asha&Email=a@b.com&Password=secret123&ConfirmPassword=secret123&Age=20
        // &ExamDate=2026-12-07&Courses=CSC378&Courses=CSC479&Address.City=Kathmandu
        [HttpPost("register")]
        [IgnoreAntiforgeryToken]   // lab convenience for testing with curl; keep the token in real forms
        public IActionResult Register([FromForm] Registration model)
        {
            if (!ModelState.IsValid)
            {
                var errors = ModelState
                    .Where(kv => kv.Value!.Errors.Count > 0)
                    .Select(kv => $"{kv.Key}: {string.Join("; ", kv.Value!.Errors.Select(e => e.ErrorMessage))}");
                return BadRequest(string.Join("\n", errors));
            }
            return Content($"Registered {model.FullName} from {model.Address.City} for {string.Join(", ", model.Courses)}");
        }

        // POST /binding/json   Content-Type: application/json   {"fullName":"Asha", ...}
        [HttpPost("json")]
        public IActionResult Json([FromBody] Registration model)
        {
            // In [ApiController] classes an invalid model returns 400 automatically
            return ModelState.IsValid ? Ok(model) : ValidationProblem(ModelState);
        }

        // TryUpdateModelAsync: bind only selected properties onto an existing object
        [HttpPost("update-city")]
        [IgnoreAntiforgeryToken]
        public async System.Threading.Tasks.Task<IActionResult> UpdateCity()
        {
            var address = new Address { City = "Pokhara", Ward = "5" };
            bool ok = await TryUpdateModelAsync(address, "", a => a.City);
            return Content($"updated={ok}, city={address.City}, ward={address.Ward}");
        }
    }
}
