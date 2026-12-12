// Course: CSC378 NET Centric Computing
// Unit 8: Common Vulnerabilities - Open Redirect attacks
// After login an app sends the user back to ?returnUrl=... . If it redirects to
// ANY url, a phishing link like /Account/LoginUnsafe?returnUrl=https://evil.example
// lands the user on the attacker's look-alike site. The safe actions accept only
// local URLs with Url.IsLocalUrl or LocalRedirect.
// Setup: dotnet new web -o RedirectDemo; replace Program.cs with this file; dotnet run   (ASP.NET Core 6+)
// Try: /Account/LoginUnsafe?returnUrl=https://evil.example, /Account/LoginSafe?returnUrl=https://evil.example, /Account/Check
using System.Linq;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();
var app = builder.Build();
app.MapControllers();
app.MapGet("/", () => "Home page");
app.Run();

[Route("Account")]
public class AccountController : Controller
{
    // (password checking omitted: pretend the login has just succeeded)

    // VULNERABLE: trusts the query string completely
    [HttpGet("LoginUnsafe")]
    public IActionResult LoginUnsafe(string returnUrl) => Redirect(returnUrl);

    // SAFE 1: check, and fall back to the home page
    [HttpGet("LoginSafe")]
    public IActionResult LoginSafe(string? returnUrl)
    {
        if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
            return Redirect(returnUrl);
        return Redirect("/");                      // or RedirectToAction("Index", "Home")
    }

    // SAFE 2: LocalRedirect throws InvalidOperationException for non-local URLs
    [HttpGet("LoginLocal")]
    public IActionResult LoginLocal(string returnUrl = "/") => LocalRedirect(returnUrl);

    // How Url.IsLocalUrl classifies some tricky inputs
    [HttpGet("Check")]
    public IActionResult Check()
    {
        string[] urls = { "/Students", "~/Students/Details/1", "Students", "https://evil.example",
                          "//evil.example", "/\\evil.example", "http://localhost/x" };
        return Content(string.Join("\n", urls.Select(u => $"{u,-24} local: {Url.IsLocalUrl(u)}")));
    }
}
