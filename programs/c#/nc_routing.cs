// Course: CSC378 NET Centric Computing
// Unit 4: URL Routing and features
// Conventional routes (default + a custom "blog" route with constraints and
// defaults) and attribute routing ([Route], [HttpGet] templates, optional and
// constrained parameters, route names), plus generating URLs with Url.Action/
// Url.RouteUrl so links never hard-code paths.
// Setup: dotnet new web -o Routing; replace Program.cs with this file; dotnet run
// Try: /, /Products/Details/3, /blog/2024/05/hello, /catalog, /catalog/7, /catalog/search/phone, /catalog/7/reviews?page=2
// (ASP.NET Core 6+; the empty 'web' template avoids a clash with the mvc template's HomeController)
using System;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllersWithViews();
var app = builder.Build();
app.UseRouting();

// More specific conventional routes must come before the general default route
app.MapControllerRoute(
    name: "blog",
    pattern: "blog/{year:int:range(2000,2100)}/{month:int:range(1,12)}/{slug}",
    defaults: new { controller = "Blog", action = "Post" });

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.MapControllers();   // enables attribute-routed controllers
app.Run();

// ---------- reached through conventional routing ----------
public class HomeController : Controller
{
    public IActionResult Index()
    {
        // URL generation uses the route table, so links stay correct if routes change
        string details = Url.Action("Details", "Products", new { id = 3 })!;        // /Products/Details/3
        string blog = Url.RouteUrl("blog", new { year = 2024, month = 5, slug = "hello" })!; // /blog/2024/5/hello
        string product = Url.RouteUrl("productById", new { id = 7 })!;              // /catalog/7
        return Content($"Links:\n{details}\n{blog}\n{product}");
    }
}

public class ProductsController : Controller
{
    // /Products/Details/3 : {id} comes from the default route
    public IActionResult Details(int id) => Content($"Product {id} (conventional route)");
}

public class BlogController : Controller
{
    public IActionResult Post(int year, int month, string slug)
        => Content($"Blog post '{slug}' from {year}-{month:D2}");
}

// ---------- attribute routing ----------
[Route("catalog")]                                   // route prefix for the whole controller
public class CatalogController : Controller
{
    [HttpGet("")]                                    // GET /catalog
    public IActionResult List() => Content("All catalog items");

    [HttpGet("{id:int}", Name = "productById")]      // GET /catalog/7 (int only)
    public IActionResult ById(int id) => Content($"Catalog item {id}");

    [HttpGet("search/{term:alpha:minlength(3)}")]   // GET /catalog/search/phone
    public IActionResult Search(string term) => Content($"Searching for {term}");

    [HttpGet("{id:int}/reviews/{rating:int?}")]      // optional segment; page from query string
    public IActionResult Reviews(int id, int? rating, [FromQuery] int page = 1)
        => Content($"Reviews of {id}, rating filter {(rating?.ToString() ?? "any")}, page {page}");

    [HttpPost("")]                                   // POST /catalog (same URL, different verb)
    public IActionResult Create() => Content("Created");

    [Route("/about-catalog")]                        // leading '/' ignores the controller prefix
    public IActionResult About() => Content("About the catalog");

    [HttpGet("[action]")]                            // token replacement: GET /catalog/Featured
    public IActionResult Featured() => Content("Featured items");
}
