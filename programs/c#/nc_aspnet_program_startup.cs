// Course: CSC378 NET Centric Computing
// Unit 3/4: ASP.NET Core Architecture - Program.cs, hosting, services and the request pipeline
// The entry point of an ASP.NET Core MVC app: registering services in the DI
// container (MVC, EF Core DbContext, session, auth, own services), then building
// the middleware pipeline and the default MVC route. The .NET Core 3.x
// Startup-class form is shown in the comment at the bottom.
// Setup: dotnet new mvc -o College; replace Program.cs with this file; dotnet run
// (ASP.NET Core 6+; needs: dotnet add package Microsoft.EntityFrameworkCore.SqlServer)
using Microsoft.AspNetCore.Builder;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Configuration;

var builder = WebApplication.CreateBuilder(args);   // Kestrel, configuration, logging, DI

// ---------- 1. ConfigureServices: register services in the IoC container ----------
builder.Services.AddControllersWithViews();          // MVC: controllers + Razor views
builder.Services.AddRazorPages();                    // Razor Pages (nc_razor_pages.cs)

// EF Core with a connection string from appsettings.json:
//   "ConnectionStrings": { "CollegeDb": "Server=(localdb)\\MSSQLLocalDB;Database=College;Trusted_Connection=True" }
builder.Services.AddDbContext<CollegeDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("CollegeDb")));

builder.Services.AddDistributedMemoryCache();        // backing store for session
builder.Services.AddSession(o => o.IdleTimeout = System.TimeSpan.FromMinutes(20));
builder.Services.AddMemoryCache();

// application services with their lifetimes (see nc_di_service_lifetimes.cs)
builder.Services.AddScoped<IStudentRepository, EfStudentRepository>();

// ---------- 2. Configure: build the middleware pipeline (order matters!) ----------
var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseDeveloperExceptionPage();                 // detailed errors only in development
}
else
{
    app.UseExceptionHandler("/Home/Error");          // friendly error page
    app.UseHsts();                                   // Strict-Transport-Security header
}

app.UseHttpsRedirection();                           // HTTP -> HTTPS
app.UseStaticFiles();                                // serves wwwroot/css, js, images
app.UseRouting();                                    // matches the URL to an endpoint
app.UseSession();
app.UseAuthentication();                             // who are you?
app.UseAuthorization();                              // are you allowed?

// conventional route: /{controller}/{action}/{id?}  e.g. /Students/Details/5
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");
app.MapRazorPages();

app.Run();                                           // start Kestrel and listen

// ---------- minimal types so the file is self-contained ----------
public class CollegeDbContext : DbContext
{
    public CollegeDbContext(DbContextOptions<CollegeDbContext> options) : base(options) { }
}
public interface IStudentRepository { }
public class EfStudentRepository : IStudentRepository
{
    private readonly CollegeDbContext db;
    public EfStudentRepository(CollegeDbContext db) { this.db = db; }   // DbContext injected
}

/* ---- The same app in ASP.NET Core 3.x style (Program + Startup) ----
public class Program
{
    public static void Main(string[] args) => CreateHostBuilder(args).Build().Run();
    public static IHostBuilder CreateHostBuilder(string[] args) =>
        Host.CreateDefaultBuilder(args)
            .ConfigureWebHostDefaults(web => web.UseStartup<Startup>());
}
public class Startup
{
    public Startup(IConfiguration configuration) { Configuration = configuration; }
    public IConfiguration Configuration { get; }

    public void ConfigureServices(IServiceCollection services)
    {
        services.AddControllersWithViews();
        services.AddDbContext<CollegeDbContext>(o => o.UseSqlServer(Configuration.GetConnectionString("CollegeDb")));
    }

    public void Configure(IApplicationBuilder app, IWebHostEnvironment env)
    {
        if (env.IsDevelopment()) app.UseDeveloperExceptionPage();
        app.UseStaticFiles();
        app.UseRouting();
        app.UseAuthorization();
        app.UseEndpoints(e => e.MapControllerRoute("default", "{controller=Home}/{action=Index}/{id?}"));
    }
}
*/
