// Course: CSC378 NET Centric Computing
// Unit 8: Common Vulnerabilities - Cross-site Scripting (XSS) attacks
// Reflected and stored XSS: the unsafe endpoints paste user input into HTML,
// the safe ones encode it for its context (HtmlEncoder, JavaScriptEncoder,
// UrlEncoder) and send a Content-Security-Policy header. Razor views encode
// @values automatically; Html.Raw turns that off (see razor/nc_razor_syntax.cshtml).
// Setup: dotnet new web -o XssDemo; replace Program.cs with this file; dotnet run   (ASP.NET Core 6+)
// Try: /unsafe?q=<script>alert(1)</script>  then  /safe?q=<script>alert(1)</script>  (view source)
using System.Collections.Concurrent;
using System.Linq;
using System.Text.Encodings.Web;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;

var app = WebApplication.Create(args);
var comments = new ConcurrentQueue<string>();

// security headers on every response (defence in depth)
app.Use(async (context, next) =>
{
    context.Response.Headers["Content-Security-Policy"] = "default-src 'self'; script-src 'self'";  // blocks inline scripts
    context.Response.Headers["X-Content-Type-Options"] = "nosniff";
    await next();
});

// ---------- reflected XSS ----------
// VULNERABLE: the query string becomes markup, so <script> runs in the victim's browser
app.MapGet("/unsafe", (string? q) =>
    Results.Content($"<html><body><p>You searched for: {q}</p></body></html>", "text/html"));

// SAFE: HTML-encode untrusted data before writing it into HTML
app.MapGet("/safe", (string? q) =>
{
    string encoded = HtmlEncoder.Default.Encode(q ?? "");          // < becomes &lt; and so on
    return Results.Content($"<html><body><p>You searched for: {encoded}</p></body></html>", "text/html");
});

// ---------- stored XSS ----------
app.MapPost("/comments", async (HttpRequest request) =>     // (no CSRF check here: see nc_security_csrf.cs)
{
    var form = await request.ReadFormAsync();
    comments.Enqueue(form["text"].ToString());   // store as given; encode on OUTPUT, not on input
    return Results.Redirect("/comments");
});

app.MapGet("/comments", (bool? raw) =>
{
    var items = comments.Select(c => raw == true
        ? $"<li>{c}</li>"                                    // VULNERABLE when ?raw=true
        : $"<li>{HtmlEncoder.Default.Encode(c)}</li>");      // SAFE
    return Results.Content("<ul>" + string.Concat(items) + "</ul>", "text/html");
});

// ---------- other contexts need other encoders ----------
app.MapGet("/contexts", (string? name) =>
{
    name ??= "O'Brien <b>\"x\"</b>";
    string html = HtmlEncoder.Default.Encode(name);             // element text / attribute value
    string js = JavaScriptEncoder.Default.Encode(name);         // inside a JavaScript string literal
    string url = UrlEncoder.Default.Encode(name);               // inside a query string
    return Results.Text($"input : {name}\nhtml  : {html}\njs    : {js}\nurl   : {url}\n");
});

app.Run();
