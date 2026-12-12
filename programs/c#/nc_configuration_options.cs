// Course: CSC378 NET Centric Computing
// Unit 4: Configuration in ASP.NET Core - appsettings.json, environments, Options pattern
// Reading values with IConfiguration (keys, sections, connection strings),
// binding a section to a strongly typed class with IOptions<T>, and how
// providers override each other (appsettings.json < appsettings.{Environment}.json
// < user secrets < environment variables < command line).
// Setup: dotnet new web; add the JSON below as appsettings.json; replace Program.cs; dotnet run
// Try: /config, /smtp; override with: dotnet run --Smtp:Port=2525   (ASP.NET Core 6+)
/* appsettings.json
{
  "AppTitle": "College Portal",
  "ConnectionStrings": { "CollegeDb": "Server=(localdb)\\MSSQLLocalDB;Database=College;Trusted_Connection=True" },
  "Smtp": { "Host": "smtp.example.com", "Port": 587, "UseSsl": true },
  "Logging": { "LogLevel": { "Default": "Information" } }
}
   Environment variable form of Smtp:Port is  Smtp__Port=2525
   Environment is chosen by ASPNETCORE_ENVIRONMENT=Development|Staging|Production */
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Options;

var builder = WebApplication.CreateBuilder(args);   // loads all default configuration providers

// Options pattern: bind the "Smtp" section to SmtpSettings and register it in DI
builder.Services.Configure<SmtpSettings>(builder.Configuration.GetSection("Smtp"));
builder.Services.AddTransient<EmailService>();

var app = builder.Build();

app.MapGet("/config", (IConfiguration config, IWebHostEnvironment env) =>
{
    string title = config["AppTitle"] ?? "(missing)";              // simple key
    int port = config.GetValue<int>("Smtp:Port");                  // ':' separates sections
    string? cs = config.GetConnectionString("CollegeDb");          // ConnectionStrings:CollegeDb
    string level = config.GetSection("Logging:LogLevel")["Default"] ?? "";
    return Results.Text(
        $"Environment : {env.EnvironmentName}\n" +
        $"AppTitle    : {title}\nSmtp:Port   : {port}\n" +
        $"CollegeDb   : {cs}\nLogLevel    : {level}");
});

app.MapGet("/smtp", (EmailService email) => Results.Text(email.Describe()));

app.Run();

public class SmtpSettings
{
    public string Host { get; set; } = "";
    public int Port { get; set; }
    public bool UseSsl { get; set; }
}

public class EmailService
{
    private readonly SmtpSettings settings;
    // IOptions<T> is injected; .Value is the bound object
    public EmailService(IOptions<SmtpSettings> options) { settings = options.Value; }
    public string Describe() => $"Would send mail via {settings.Host}:{settings.Port} (SSL={settings.UseSsl})";
}
