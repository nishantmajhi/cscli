// Course: CSC378 NET Centric Computing
// Unit 4: Web API Applications - JSON
// System.Text.Json, the serializer ASP.NET Core uses for API results: object ->
// JSON and back, naming policy, indentation, [JsonPropertyName], [JsonIgnore],
// enums as strings, collections, and reading unknown JSON with JsonDocument.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;
using System.Text.Json;
using System.Text.Json.Serialization;

public enum Level { Beginner, Intermediate, Advanced }

public class Course
{
    public string Code { get; set; } = "";
    public string Title { get; set; } = "";
    public int Credits { get; set; }
    public Level Level { get; set; }
    public List<string> Labs { get; set; } = new();

    [JsonPropertyName("teacher_name")]          // custom name in JSON
    public string? Teacher { get; set; }

    [JsonIgnore]                                 // never sent to the client
    public string InternalNote { get; set; } = "secret";
}

public static class JsonDemo
{
    public static void Main()
    {
        var course = new Course
        {
            Code = "CSC378", Title = "NET Centric Computing", Credits = 3,
            Level = Level.Intermediate, Labs = new() { "LINQ", "MVC", "Web API" }, Teacher = "R. Sharma"
        };

        // 1. default: PascalCase names, compact
        string compact = JsonSerializer.Serialize(course);
        Console.WriteLine("Default     : " + compact);

        // 2. the options ASP.NET Core uses for Web APIs (camelCase) + pretty printing + enum names
        var options = new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
            WriteIndented = true,
            Converters = { new JsonStringEnumConverter() },
            DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull
        };
        string pretty = JsonSerializer.Serialize(course, options);
        Console.WriteLine("Web style   :\n" + pretty);

        // 3. JSON -> object (case-insensitive matching like ASP.NET Core model binding)
        string body = "{\"code\":\"CSC479\",\"title\":\"Game Technology\",\"credits\":3,\"level\":\"Advanced\",\"labs\":[\"Unity\"]}";
        var readOptions = new JsonSerializerOptions(options) { PropertyNameCaseInsensitive = true };
        Course? parsed = JsonSerializer.Deserialize<Course>(body, readOptions);
        Console.WriteLine($"Deserialized: {parsed!.Code} {parsed.Title}, {parsed.Level}, labs={parsed.Labs.Count}, teacher={parsed.Teacher ?? "null"}");

        // 4. collections and anonymous objects (what return Ok(new { ... }) produces)
        var list = new List<Course> { course, parsed };
        Console.WriteLine("List        : " + JsonSerializer.Serialize(list.ConvertAll(c => new { c.Code, c.Credits })));
        var dict = new Dictionary<string, int> { ["CSC378"] = 3, ["CSC479"] = 3 };
        Console.WriteLine("Dictionary  : " + JsonSerializer.Serialize(dict));

        // 5. reading JSON whose shape you do not have a class for
        using JsonDocument doc = JsonDocument.Parse("{\"status\":\"ok\",\"data\":{\"students\":[{\"name\":\"Asha\",\"gpa\":3.7},{\"name\":\"Bibek\",\"gpa\":3.1}]}}");
        JsonElement students = doc.RootElement.GetProperty("data").GetProperty("students");
        Console.WriteLine($"JsonDocument: status={doc.RootElement.GetProperty("status").GetString()}, {students.GetArrayLength()} students");
        foreach (JsonElement s in students.EnumerateArray())
            Console.WriteLine($"  {s.GetProperty("name").GetString()} gpa {s.GetProperty("gpa").GetDouble()}");

        // 6. invalid JSON throws JsonException (an API returns 400 Bad Request for this)
        try { JsonSerializer.Deserialize<Course>("{\"Credits\": \"three\"}"); }
        catch (JsonException e) { Console.WriteLine("JsonException: " + e.Message); }
    }
}
