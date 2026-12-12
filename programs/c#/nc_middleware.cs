// Course: CSC378 NET Centric Computing
// Unit 3: ASP.NET Core Architecture - the middleware pipeline
// Inline middleware with app.Use (calls next) and app.Run (terminal), branching
// with app.Map and MapWhen, a reusable convention-based middleware class
// (request timing + header) with an extension method, and short-circuiting.
// Setup: dotnet new web -o Pipeline; replace Program.cs with this file; dotnet run
// Try: /, /hello, /health, /?blocked=1   (ASP.NET Core 6+)
using System;
using System.Diagnostics;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;

var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

// 1. Custom middleware class (registered via extension method)
app.UseRequestTiming();

// 2. Inline middleware: code before next() runs on the way in, after it on the way out
app.Use(async (context, next) =>
{
    Console.WriteLine($"--> {context.Request.Method} {context.Request.Path}");
    await next(context);
    Console.WriteLine($"<-- {context.Response.StatusCode}");
});

// 3. Short-circuit: do not call next, so later middleware never runs
app.Use(async (context, next) =>
{
    if (context.Request.Query.ContainsKey("blocked"))
    {
        context.Response.StatusCode = StatusCodes.Status403Forbidden;
        await context.Response.WriteAsync("Blocked by middleware");
        return;
    }
    await next(context);
});

// 4. Branching: /health gets its own small pipeline
app.Map("/health", health => health.Run(async ctx => await ctx.Response.WriteAsync("Healthy")));

// 5. Conditional branch on any predicate
app.MapWhen(ctx => ctx.Request.Path.StartsWithSegments("/hello"),
    branch => branch.Run(async ctx =>
        await ctx.Response.WriteAsync($"Hello {ctx.Request.Query["name"].FirstOrDefault() ?? "world"}")));

// 6. Terminal middleware: end of the pipeline
app.Run(async context =>
{
    context.Response.ContentType = "text/plain";
    await context.Response.WriteAsync("Reached the end of the pipeline");
});

app.Run();

// ---------- convention-based middleware class ----------
public class RequestTimingMiddleware
{
    private readonly RequestDelegate next;
    private readonly ILogger<RequestTimingMiddleware> logger;

    // RequestDelegate 'next' is the rest of the pipeline; other dependencies come from DI
    public RequestTimingMiddleware(RequestDelegate next, ILogger<RequestTimingMiddleware> logger)
    {
        this.next = next;
        this.logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        var sw = Stopwatch.StartNew();
        context.Response.OnStarting(() =>
        {
            // headers must be set before the response body starts
            context.Response.Headers["X-Elapsed-Ms"] = sw.ElapsedMilliseconds.ToString();
            return Task.CompletedTask;
        });
        await next(context);
        logger.LogInformation("{Path} took {Ms} ms", context.Request.Path, sw.ElapsedMilliseconds);
    }
}

public static class RequestTimingExtensions
{
    public static IApplicationBuilder UseRequestTiming(this IApplicationBuilder app)
        => app.UseMiddleware<RequestTimingMiddleware>();
}
