// Course: CSC378 NET Centric Computing
// Unit 4: Dependency Injection and IOC containers in ASP.NET Core
// Registers one service with each lifetime - Transient (new every time),
// Scoped (one per HTTP request) and Singleton (one for the app) - and shows
// their instance ids through constructor injection, [FromServices] action
// injection, HttpContext.RequestServices, and @inject in a view.
// Setup: dotnet new mvc -o DiDemo; replace Program.cs with this file; refresh /Lifetimes a few times
// (ASP.NET Core 6+)
using System;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddControllersWithViews();

builder.Services.AddTransient<ITransientService, OperationService>();
builder.Services.AddScoped<IScopedService, OperationService>();
builder.Services.AddSingleton<ISingletonService, OperationService>();
builder.Services.AddScoped<ReportService>();             // depends on the three above

var app = builder.Build();
app.MapControllerRoute("default", "{controller=Lifetimes}/{action=Index}");
app.Run();

public interface IOperation { string Id { get; } }
public interface ITransientService : IOperation { }
public interface IScopedService : IOperation { }
public interface ISingletonService : IOperation { }

public class OperationService : ITransientService, IScopedService, ISingletonService
{
    public string Id { get; } = Guid.NewGuid().ToString()[..6];   // short random id per instance
}

public class ReportService
{
    public ITransientService T { get; }
    public IScopedService S { get; }
    public ISingletonService G { get; }
    public ReportService(ITransientService t, IScopedService s, ISingletonService g) { T = t; S = s; G = g; }
}

public class LifetimesController : Controller
{
    private readonly ITransientService transient;
    private readonly IScopedService scoped;
    private readonly ISingletonService singleton;
    private readonly ReportService report;

    public LifetimesController(ITransientService t, IScopedService s, ISingletonService g, ReportService r)
    {
        transient = t; scoped = s; singleton = g; report = r;
    }

    public IActionResult Index([FromServices] ITransientService transientInAction)
    {
        var fromProvider = HttpContext.RequestServices.GetRequiredService<IScopedService>();
        return Content(
            $"Transient : controller={transient.Id} report={report.T.Id} action={transientInAction.Id}  (all differ)\n" +
            $"Scoped    : controller={scoped.Id} report={report.S.Id} provider={fromProvider.Id}  (same within a request)\n" +
            $"Singleton : controller={singleton.Id} report={report.G.Id}  (same for every request)\n\n" +
            "Refresh: transient and scoped ids change, the singleton id stays.\n" +
            "Rule: never inject a scoped service (e.g. DbContext) into a singleton.\n" +
            "In a view: @inject ISingletonService Single  then  @Single.Id");
    }
}
