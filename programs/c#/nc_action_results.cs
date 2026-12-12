// Course: CSC378 NET Centric Computing
// Unit 4: Controllers and Actions - Create Actions and Action Results Types
// One controller returning each common IActionResult: ViewResult (with ViewData,
// ViewBag and a model), PartialView, Content, Json, File, Redirect/RedirectToAction/
// LocalRedirect, StatusCode, NotFound, BadRequest, Ok, NoContent, Unauthorized, Challenge.
// View: programs/razor/nc_action_results.cshtml -> Views/Demo/Index.cshtml
// Setup: dotnet new mvc; add this file under Controllers/; run and browse /Demo/...  (ASP.NET Core 6+)
using System;
using System.Text;
using Microsoft.AspNetCore.Mvc;

namespace College.Controllers
{
    public class DemoController : Controller
    {
        // /Demo  -> ViewResult (Views/Demo/Index.cshtml)
        public IActionResult Index()
        {
            ViewData["Title"] = "Action results";       // dictionary
            ViewBag.ServerTime = DateTime.Now;          // dynamic wrapper over ViewData
            string[] model = { "View", "Content", "Json", "File", "Redirect", "StatusCode" };
            return View(model);
        }

        // /Demo/Text -> plain text
        public ContentResult Text() => Content("Plain text from an action", "text/plain");

        // /Demo/Html -> raw HTML content
        public IActionResult Html() => Content("<h2>HTML string</h2>", "text/html", Encoding.UTF8);

        // /Demo/Data -> JSON
        public JsonResult Data() => Json(new { course = "CSC378", credits = 3, units = new[] { 1, 2, 3 } });

        // /Demo/Download -> file download
        public FileResult Download()
        {
            byte[] bytes = Encoding.UTF8.GetBytes("Roll,Name\n1,Asha\n2,Bikash\n");
            return File(bytes, "text/csv", "students.csv");
        }

        // /Demo/Go -> 302 to another action (URL generated from routing)
        public IActionResult Go() => RedirectToAction(nameof(Index));

        // /Demo/External -> 302 to an absolute URL
        public RedirectResult External() => Redirect("https://dotnet.microsoft.com/");

        // /Demo/Moved -> 301 permanent redirect
        public IActionResult Moved() => RedirectToActionPermanent(nameof(Index));

        // /Demo/Local?returnUrl=/Demo -> only same-site URLs (see nc_security_open_redirect.cs)
        public IActionResult Local(string returnUrl) => LocalRedirect(returnUrl ?? "/");

        // /Demo/Item/5 -> 200 with object, 404, or 400 depending on input
        public IActionResult Item(int id)
        {
            if (id <= 0) return BadRequest("id must be positive");   // 400
            if (id > 100) return NotFound();                          // 404
            return Ok(new { id, name = "Item " + id });               // 200 + JSON body
        }

        public IActionResult Nothing() => NoContent();                // 204
        public IActionResult Teapot() => StatusCode(418, "I'm a teapot");
        public IActionResult Secret() => Unauthorized();              // 401
        public IActionResult Login() => Challenge();                  // ask the auth handler to sign in

        // /Demo/Row -> partial view (HTML fragment, no layout), e.g. for AJAX
        public IActionResult Row() => PartialView("_Row", "partial content");

        // Not an action: helper methods should be non-public or marked [NonAction]
        [NonAction]
        public string Helper() => "not reachable by URL";
    }
}
