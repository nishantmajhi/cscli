// Course: CSC378 NET Centric Computing
// Unit 8: Authorization - Roles, Claims and Policies; securing controllers and action methods
// Cookie authentication with a ClaimsPrincipal (name, role, program, semester
// claims), then [Authorize], [AllowAnonymous], [Authorize(Roles=...)],
// claim-based and custom-requirement policies, and checks inside an action.
// Demo users live in a dictionary; real apps use Identity (nc_identity_authentication.cs).
// Setup: dotnet new web -o AuthDemo; replace Program.cs with this file; dotnet run   (ASP.NET Core 6+)
// Try (curl -c jar -b jar): POST /account/login (form: username=asha&password=asha123), then
//   GET /courses, /courses/admin, /courses/csit, /courses/electives, /courses/whoami; POST /account/logout
using System.Collections.Generic;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllers();

// Authentication: who are you?  (an encrypted cookie holds the user's claims)
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(o =>
    {
        o.LoginPath = "/account/login";          // where [Authorize] sends anonymous users
        o.AccessDeniedPath = "/account/denied";  // where it sends users without permission
        o.Cookie.HttpOnly = true;
    });

// Authorization: what may you do?  Policies combine requirements.
builder.Services.AddAuthorization(o =>
{
    o.AddPolicy("CsitOnly", p => p.RequireClaim("Program", "CSIT"));                 // claim with value
    o.AddPolicy("StaffOnly", p => p.RequireRole("Teacher", "Admin"));               // either role
    o.AddPolicy("SeniorStudent", p => p.AddRequirements(new MinimumSemesterRequirement(5)));  // custom
});
builder.Services.AddSingleton<IAuthorizationHandler, MinimumSemesterHandler>();

var app = builder.Build();
app.UseRouting();
app.UseAuthentication();     // order matters: authenticate first,
app.UseAuthorization();      // then authorize
app.MapControllers();
app.Run();

// ---------- custom requirement + handler ----------
public class MinimumSemesterRequirement : IAuthorizationRequirement
{
    public int Semester { get; }
    public MinimumSemesterRequirement(int semester) => Semester = semester;
}

public class MinimumSemesterHandler : AuthorizationHandler<MinimumSemesterRequirement>
{
    protected override Task HandleRequirementAsync(AuthorizationHandlerContext context, MinimumSemesterRequirement req)
    {
        var claim = context.User.FindFirst("Semester");
        if (claim != null && int.TryParse(claim.Value, out int sem) && sem >= req.Semester)
            context.Succeed(req);                    // otherwise do nothing: the policy fails
        return Task.CompletedTask;
    }
}

// ---------- sign in / sign out ----------
[Route("account")]
public class AccountController : ControllerBase
{
    // username -> (password, role, program, semester).  Demo only: never store plain passwords.
    static readonly Dictionary<string, (string Pass, string Role, string Program, int Semester)> Users = new()
    {
        ["asha"] = ("asha123", "Student", "CSIT", 6),
        ["bibek"] = ("bibek123", "Student", "BIT", 2),
        ["rita"] = ("rita123", "Teacher", "CSIT", 0),
        ["admin"] = ("admin123", "Admin", "CSIT", 0),
    };

    [HttpGet("login")]
    public IActionResult LoginPage(string? returnUrl) => Content($"Please POST username/password to /account/login (returnUrl={returnUrl})");

    [HttpPost("login")]
    public async Task<IActionResult> Login([FromForm] string username, [FromForm] string password)
    {
        if (!Users.TryGetValue(username, out var u) || u.Pass != password)
            return Unauthorized("Invalid username or password");

        var claims = new List<Claim>
        {
            new Claim(ClaimTypes.Name, username),
            new Claim(ClaimTypes.Role, u.Role),
            new Claim("Program", u.Program),
            new Claim("Semester", u.Semester.ToString()),
        };
        var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
        await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, new ClaimsPrincipal(identity));
        return Ok($"Signed in as {username} ({u.Role})");
    }

    [HttpPost("logout")]
    public async Task<IActionResult> Logout()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return Ok("Signed out");
    }

    [HttpGet("denied")]
    public IActionResult Denied() => StatusCode(403, "Access denied: you are signed in but not allowed here");
}

// ---------- protected resources ----------
[Authorize]                                   // every action needs a signed-in user...
[Route("courses")]
public class CoursesController : ControllerBase
{
    [HttpGet("")]
    public IActionResult Index() => Ok($"Course list for {User.Identity!.Name}");

    [AllowAnonymous]                          // ...except this one
    [HttpGet("public")]
    public IActionResult Public() => Ok("Syllabus summary (anyone)");

    [Authorize(Roles = "Admin")]              // role-based
    [HttpGet("admin")]
    public IActionResult Admin() => Ok("Admin panel");

    [Authorize(Policy = "StaffOnly")]
    [HttpGet("marks-entry")]
    public IActionResult MarksEntry() => Ok("Enter internal marks");

    [Authorize(Policy = "CsitOnly")]          // claim-based
    [HttpGet("csit")]
    public IActionResult Csit() => Ok("CSIT lab schedule");

    [Authorize(Policy = "SeniorStudent")]     // custom requirement
    [HttpGet("electives")]
    public IActionResult Electives() => Ok("Choose your electives");

    [HttpGet("whoami")]
    public IActionResult WhoAmI() =>
        Ok(new
        {
            name = User.Identity!.Name,
            isTeacher = User.IsInRole("Teacher"),     // checks inside an action
            claims = User.Claims.Select(c => $"{c.Type.Split('/').Last()}={c.Value}")
        });
}
