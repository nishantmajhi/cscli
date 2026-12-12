// Course: CSC378 NET Centric Computing
// Unit 4: Web API Applications - calling a REST API from C# with HttpClient
// Starts a tiny in-process JSON API (HttpListener on port 18081) so it runs
// anywhere, then consumes it with HttpClient: GET, POST (201 + Location), PUT,
// DELETE, status codes, headers and System.Net.Http.Json helpers.
// To call nc_web_api_controller.cs instead, change BaseUrl to its address.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Http.Json;
using System.Text.Json;
using System.Threading.Tasks;

public record Book(int Id, string Title, decimal Price);

public static class HttpClientDemo
{
    const string BaseUrl = "http://localhost:18081/";

    public static async Task Main()
    {
        using var server = StartFakeApi();

        // one HttpClient for the whole app (in ASP.NET Core inject IHttpClientFactory instead)
        using var client = new HttpClient { BaseAddress = new Uri(BaseUrl), Timeout = TimeSpan.FromSeconds(10) };
        client.DefaultRequestHeaders.Add("Accept", "application/json");

        // GET + deserialize JSON into objects
        List<Book>? books = await client.GetFromJsonAsync<List<Book>>("api/books");
        Console.WriteLine("GET    api/books -> " + string.Join(", ", books!.Select(b => $"{b.Id}:{b.Title}")));

        // POST JSON body; read status code, Location header and body
        HttpResponseMessage created = await client.PostAsJsonAsync("api/books", new Book(0, "Learn ASP.NET Core 3", 2800));
        Book? newBook = await created.Content.ReadFromJsonAsync<Book>();
        Console.WriteLine($"POST   api/books -> {(int)created.StatusCode} {created.StatusCode}, Location: {created.Headers.Location}, id={newBook!.Id}");

        // PUT
        var put = await client.PutAsJsonAsync($"api/books/{newBook.Id}", newBook with { Price = 2500 });
        Console.WriteLine($"PUT    api/books/{newBook.Id} -> {(int)put.StatusCode} {put.StatusCode}");

        // GET a missing item: check IsSuccessStatusCode instead of catching exceptions
        var missing = await client.GetAsync("api/books/99");
        Console.WriteLine($"GET    api/books/99 -> {(int)missing.StatusCode} {missing.StatusCode}, success={missing.IsSuccessStatusCode}");

        // DELETE
        var del = await client.DeleteAsync("api/books/1");
        Console.WriteLine($"DELETE api/books/1 -> {(int)del.StatusCode} {del.StatusCode}");

        // raw string body, then the final list
        string raw = await client.GetStringAsync("api/books");
        Console.WriteLine("Final JSON: " + raw);

        // EnsureSuccessStatusCode throws HttpRequestException for 4xx/5xx
        try { (await client.GetAsync("api/books/42")).EnsureSuccessStatusCode(); }
        catch (HttpRequestException e) { Console.WriteLine("HttpRequestException: " + e.StatusCode); }
    }

    // ---------- a minimal REST server so the client has something to talk to ----------
    static HttpListener StartFakeApi()
    {
        var books = new Dictionary<int, Book> { [1] = new Book(1, "ASP.NET Core in Action", 3500), [2] = new Book(2, "C# 8.0 and .NET Core 3.0", 4200) };
        var web = new JsonSerializerOptions(JsonSerializerDefaults.Web);   // camelCase, case-insensitive
        var listener = new HttpListener();
        listener.Prefixes.Add(BaseUrl);
        listener.Start();
        _ = Task.Run(async () =>
        {
            while (listener.IsListening)
            {
                HttpListenerContext ctx;
                try { ctx = await listener.GetContextAsync(); } catch { return; }
                var req = ctx.Request; var res = ctx.Response;
                string[] parts = req.Url!.AbsolutePath.Trim('/').Split('/');   // api, books, {id}
                int? id = parts.Length == 3 && int.TryParse(parts[2], out int n) ? n : null;
                object? body = null; res.StatusCode = 200;
                switch (req.HttpMethod)
                {
                    case "GET" when id is null: body = books.Values.OrderBy(b => b.Id); break;
                    case "GET": if (books.TryGetValue(id.Value, out var b1)) body = b1; else res.StatusCode = 404; break;
                    case "POST":
                        var nb = JsonSerializer.Deserialize<Book>(new StreamReader(req.InputStream).ReadToEnd(), web)!;
                        nb = nb with { Id = books.Keys.Max() + 1 }; books[nb.Id] = nb; body = nb;
                        res.StatusCode = 201; res.AddHeader("Location", $"{BaseUrl}api/books/{nb.Id}"); break;
                    case "PUT":
                        books[id!.Value] = JsonSerializer.Deserialize<Book>(new StreamReader(req.InputStream).ReadToEnd(), web)!;
                        res.StatusCode = 204; break;
                    case "DELETE": res.StatusCode = books.Remove(id!.Value) ? 204 : 404; break;
                }
                if (body != null)
                {
                    res.ContentType = "application/json";
                    byte[] bytes = JsonSerializer.SerializeToUtf8Bytes(body, web);
                    await res.OutputStream.WriteAsync(bytes);
                }
                res.Close();
            }
        });
        return listener;
    }
}
