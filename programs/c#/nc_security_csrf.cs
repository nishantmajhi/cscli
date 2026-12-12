// Course: CSC378 NET Centric Computing
// Unit 8: Common Vulnerabilities - Cross-site Request Forgery (CSRF)
// A signed-in user's browser sends the auth cookie with every request, even
// one started by another site's hidden form. TransferUnsafe accepts such a
// forged POST; Transfer requires the anti-forgery token that only our own form
// (razor/nc_security_csrf.cshtml -> Views/Bank/Index.cshtml) contains.
// Setup: dotnet new web -o CsrfDemo; replace Program.cs with this file; add the view; dotnet run   (ASP.NET Core 6+)
// Try: /Bank/Login, then /Bank (real form), then /Bank/Evil (the attacker's auto-submitting page)
using System.Collections.Generic;
using System.Security.Claims;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllersWithViews();
// Alternative: protect every POST/PUT/DELETE automatically
//   builder.Services.AddControllersWithViews(o => o.Filters.Add(new AutoValidateAntiforgeryTokenAttribute()));
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(o =>
    {
        o.LoginPath = "/Bank/Login";
        // The default SameSite=Lax cookie already stops many cross-site POSTs in modern
        // browsers (Evil below is same-site, so the cookie is sent and the attack works);
        // anti-forgery tokens protect you whatever the browser or cookie settings are.
        o.Cookie.SameSite = SameSiteMode.Lax;
    });

var app = builder.Build();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllerRoute("default", "{controller=Bank}/{action=Index}");
app.Run();

public class TransferModel
{
    public string To { get; set; } = "";
    public decimal Amount { get; set; }
}

[Authorize]
public class BankController : Controller
{
    static readonly List<string> Ledger = new();

    [AllowAnonymous]
    public async Task<IActionResult> Login()
    {
        var id = new ClaimsIdentity(new[] { new Claim(ClaimTypes.Name, "asha") }, CookieAuthenticationDefaults.AuthenticationScheme);
        await HttpContext.SignInAsync(new ClaimsPrincipal(id));
        return Content("Signed in as asha. Open /Bank");
    }

    // the genuine page: the form tag helper adds a hidden __RequestVerificationToken
    public IActionResult Index() => View(Ledger);

    // VULNERABLE: any page on the internet can make the browser POST here
    [HttpPost, IgnoreAntiforgeryToken]
    public IActionResult TransferUnsafe(TransferModel m)
    {
        Ledger.Add($"UNSAFE transfer of {m.Amount} to {m.To} by {User.Identity!.Name}");
        return RedirectToAction(nameof(Index));
    }

    // SAFE: the request must carry a token matching the anti-forgery cookie
    [HttpPost, ValidateAntiForgeryToken]
    public IActionResult Transfer(TransferModel m)
    {
        Ledger.Add($"Transfer of {m.Amount} to {m.To} by {User.Identity!.Name}");
        return RedirectToAction(nameof(Index));
    }

    // What an attacker's site would serve (normally on a different domain).
    [AllowAnonymous]
    public IActionResult Evil() => Content(@"<html><body onload=""document.forms[0].submit(); document.forms[1].submit()"">
<h1>You won a prize!</h1>
<form method='post' action='/Bank/TransferUnsafe' target='f1'><input type='hidden' name='To' value='attacker'><input type='hidden' name='Amount' value='50000'></form>
<form method='post' action='/Bank/Transfer' target='f2'><input type='hidden' name='To' value='attacker'><input type='hidden' name='Amount' value='50000'></form>
<iframe name='f1'></iframe><iframe name='f2'></iframe>
</body></html>", "text/html");
}
