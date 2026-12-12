// Course: CSC378 NET Centric Computing
// Unit 7: Client-side Development - jQuery, forms and validation, SPA-style calls
// An MVC controller that serves one page plus JSON endpoints. The page
// (programs/razor/nc_client_side_ajax.cshtml -> Views/Notes/Index.cshtml) uses
// jQuery to load, add and delete notes with AJAX, jQuery Validation for the form,
// and sends the anti-forgery token in a request header.
// Setup: dotnet new mvc; add this file under Controllers/; in Program.cs add
//   builder.Services.AddAntiforgery(o => o.HeaderName = "RequestVerificationToken");
// Run: dotnet run, browse /Notes   (ASP.NET Core 6+)
using System.Collections.Concurrent;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Threading;
using Microsoft.AspNetCore.Mvc;

namespace College.Controllers
{
    public class Note
    {
        public int Id { get; set; }
        [Required, StringLength(80, MinimumLength = 3)] public string Text { get; set; } = "";
    }

    public class NotesController : Controller
    {
        private static readonly ConcurrentDictionary<int, Note> notes = new();
        private static int nextId;

        public IActionResult Index() => View(new Note());       // the page with the form

        [HttpGet]
        public IActionResult List() => Json(notes.Values.OrderBy(n => n.Id));

        [HttpPost]
        [ValidateAntiForgeryToken]                              // token comes from the request header
        public IActionResult Add([FromBody] Note note)
        {
            if (!ModelState.IsValid) return BadRequest(ModelState); // server-side check always required
            note.Id = Interlocked.Increment(ref nextId);
            notes[note.Id] = note;
            return Json(note);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult Delete(int id) => notes.TryRemove(id, out _) ? Ok() : NotFound();
    }
}
