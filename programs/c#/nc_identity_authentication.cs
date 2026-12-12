// Course: CSC378 NET Centric Computing
// Unit 8: Authentication - ASP.NET Core Identity, adding authentication and identity service configuration
// Configures Identity with EF Core (IdentityDbContext), password/lockout
// options and the application cookie, then an AccountController that uses
// UserManager and SignInManager to Register, Login (with lockout), and Logout,
// redirecting only to local URLs. Login view: programs/razor/nc_identity_authentication.cshtml.
// Setup: dotnet new mvc -o Secure; dotnet add package Microsoft.AspNetCore.Identity.EntityFrameworkCore;
//   dotnet add package Microsoft.EntityFrameworkCore.SqlServer; dotnet add package Microsoft.EntityFrameworkCore.Design;
//   replace Program.cs with this file; dotnet tool install -g dotnet-ef;
//   dotnet ef migrations add Identity; dotnet ef database update; dotnet run
// (Quick alternative: dotnet new mvc --auth Individual scaffolds all of this.) ASP.NET Core 6+. Register view: razor/nc_identity_authentication_register.cshtml
using System;
using System.ComponentModel.DataAnnotations;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllersWithViews();

builder.Services.AddDbContext<AppDbContext>(o =>
    o.UseSqlServer("Server=(localdb)\\MSSQLLocalDB;Database=SecureApp;Trusted_Connection=True;TrustServerCertificate=True"));

builder.Services.AddIdentity<AppUser, IdentityRole>(o =>
    {
        o.Password.RequiredLength = 8;
        o.Password.RequireDigit = true;
        o.Password.RequireNonAlphanumeric = false;
        o.Lockout.MaxFailedAccessAttempts = 5;               // lock after 5 wrong passwords
        o.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(10);
        o.User.RequireUniqueEmail = true;
    })
    .AddEntityFrameworkStores<AppDbContext>()                 // users/roles saved via EF Core
    .AddDefaultTokenProviders();

builder.Services.ConfigureApplicationCookie(o =>
{
    o.LoginPath = "/Account/Login";
    o.AccessDeniedPath = "/Account/Denied";
    o.ExpireTimeSpan = TimeSpan.FromHours(1);
    o.SlidingExpiration = true;
    o.Cookie.HttpOnly = true;
});

var app = builder.Build();

// Seed the roles once at startup (Register below puts every new user in "Student").
using (var scope = app.Services.CreateScope())
{
    var roles = scope.ServiceProvider.GetRequiredService<RoleManager<IdentityRole>>();
    foreach (string role in new[] { "Student", "Admin" })
        if (!await roles.RoleExistsAsync(role))
            await roles.CreateAsync(new IdentityRole(role));
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthentication();                                     // reads the cookie -> HttpContext.User
app.UseAuthorization();
app.MapControllerRoute("default", "{controller=Home}/{action=Index}/{id?}");
app.Run();

// ---------- data ----------
public class AppUser : IdentityUser                          // extra profile columns
{
    public string FullName { get; set; } = "";
}

public class AppDbContext : IdentityDbContext<AppUser>       // AspNetUsers, AspNetRoles, ... tables
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }
}

// ---------- view models ----------
public class RegisterViewModel
{
    [Required] public string FullName { get; set; } = "";
    [Required, EmailAddress] public string Email { get; set; } = "";
    [Required, DataType(DataType.Password)] public string Password { get; set; } = "";
    [Compare(nameof(Password)), DataType(DataType.Password)] public string ConfirmPassword { get; set; } = "";
}

public class LoginViewModel
{
    [Required, EmailAddress] public string Email { get; set; } = "";
    [Required, DataType(DataType.Password)] public string Password { get; set; } = "";
    [Display(Name = "Remember me")] public bool RememberMe { get; set; }
    public string? ReturnUrl { get; set; }
}

// ---------- controllers ----------
public class AccountController : Controller
{
    private readonly UserManager<AppUser> users;
    private readonly SignInManager<AppUser> signIn;

    public AccountController(UserManager<AppUser> users, SignInManager<AppUser> signIn)
    {
        this.users = users;
        this.signIn = signIn;
    }

    [HttpGet, AllowAnonymous]
    public IActionResult Register() => View();

    [HttpPost, AllowAnonymous, ValidateAntiForgeryToken]
    public async Task<IActionResult> Register(RegisterViewModel model)
    {
        if (!ModelState.IsValid) return View(model);
        var user = new AppUser { UserName = model.Email, Email = model.Email, FullName = model.FullName };
        IdentityResult result = await users.CreateAsync(user, model.Password);   // password is hashed
        if (result.Succeeded)
        {
            await users.AddToRoleAsync(user, "Student");     // role must exist (seed it at startup)
            await signIn.SignInAsync(user, isPersistent: false);
            return RedirectToAction("Index", "Home");
        }
        foreach (var e in result.Errors) ModelState.AddModelError("", e.Description);
        return View(model);
    }

    [HttpGet, AllowAnonymous]
    public IActionResult Login(string? returnUrl = null) => View(new LoginViewModel { ReturnUrl = returnUrl });

    [HttpPost, AllowAnonymous, ValidateAntiForgeryToken]
    public async Task<IActionResult> Login(LoginViewModel model)
    {
        if (!ModelState.IsValid) return View(model);
        var result = await signIn.PasswordSignInAsync(model.Email, model.Password,
                                                      model.RememberMe, lockoutOnFailure: true);
        if (result.Succeeded)
        {
            // only redirect to URLs inside this site (prevents open redirect attacks)
            if (!string.IsNullOrEmpty(model.ReturnUrl) && Url.IsLocalUrl(model.ReturnUrl))
                return Redirect(model.ReturnUrl);
            return RedirectToAction("Index", "Home");
        }
        if (result.IsLockedOut)
            ModelState.AddModelError("", "Account locked. Try again in 10 minutes.");
        else
            ModelState.AddModelError("", "Invalid login attempt.");   // do not reveal which part was wrong
        return View(model);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Logout()
    {
        await signIn.SignOutAsync();
        return RedirectToAction("Index", "Home");
    }

    public IActionResult Denied() => Content("Access denied (403)");
}

[Authorize]                                                  // any signed-in user
public class ProfileController : Controller
{
    private readonly UserManager<AppUser> users;
    public ProfileController(UserManager<AppUser> users) { this.users = users; }

    public async Task<IActionResult> Index()
    {
        AppUser? me = await users.GetUserAsync(User);        // User = ClaimsPrincipal from the cookie
        return Content($"Signed in as {me?.FullName} <{me?.Email}>");
    }
}
