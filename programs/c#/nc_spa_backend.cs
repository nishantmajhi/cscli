// Course: CSC378 NET Centric Computing
// Unit 7: Client-side Development - Single Page Application (SPA) with an ASP.NET Core back end
// The server only sends JSON (/api/todos) plus one HTML shell; the browser
// renders everything with JavaScript (fetch + DOM), like Angular or React do.
// CORS lets a SPA served from a dev server (http://localhost:3000 or :4200)
// call this API; the fallback route lets client-side URLs like /todos/2 reload.
// Setup: dotnet new web -o SpaDemo; replace Program.cs with this file; dotnet run; open /   (ASP.NET Core 6+)
// Full templates: dotnet new react  /  dotnet new angular  (ASP.NET Core + SPA project)
using System.Collections.Concurrent;
using System.Linq;
using System.Threading;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddCors(o => o.AddPolicy("spa", p => p
    .WithOrigins("http://localhost:3000", "http://localhost:4200")   // React / Angular dev servers
    .AllowAnyHeader()
    .AllowAnyMethod()));
var app = builder.Build();
app.UseCors("spa");

var todos = new ConcurrentDictionary<int, Todo>();
int nextId = 0;
foreach (var t in new[] { "Read Unit 7", "Try jQuery AJAX", "Build a React client" })
{
    int id = Interlocked.Increment(ref nextId);
    todos[id] = new Todo(id, t, false);
}

// ---------- JSON API used by the SPA ----------
app.MapGet("/api/todos", () => todos.Values.OrderBy(t => t.Id));
app.MapPost("/api/todos", (Todo input) =>
{
    if (string.IsNullOrWhiteSpace(input.Title)) return Results.BadRequest(new { error = "Title is required" });
    int id = Interlocked.Increment(ref nextId);
    var todo = new Todo(id, input.Title.Trim(), false);
    todos[id] = todo;
    return Results.Created($"/api/todos/{id}", todo);
});
app.MapPut("/api/todos/{id:int}/toggle", (int id) =>
    todos.TryGetValue(id, out var t) ? Results.Ok(todos[id] = t with { Done = !t.Done }) : Results.NotFound());
app.MapDelete("/api/todos/{id:int}", (int id) => todos.TryRemove(id, out _) ? Results.NoContent() : Results.NotFound());

// ---------- the SPA shell: any non-API URL returns the same page ----------
app.MapGet("/", () => Results.Content(Page, "text/html"));
app.MapFallback(() => Results.Content(Page, "text/html"));   // client-side routes
app.Run();

public record Todo(int Id, string Title, bool Done);

public partial class Program
{
    // In a real project this is wwwroot/index.html (+ app.UseStaticFiles(); app.MapFallbackToFile("index.html")).
    const string Page = @"
<!DOCTYPE html>
<html><head><meta charset=""utf-8""><title>Todo SPA</title></head>
<body>
<h1>Todos</h1>
<form id=""f""><input id=""title"" placeholder=""New todo"" required minlength=""3""> <button>Add</button></form>
<p id=""err"" style=""color:red""></p>
<ul id=""list""></ul>
<script>
// state -> render: the same idea as React's useState + JSX or Angular's components
let todos = [];
async function load() { todos = await (await fetch('/api/todos')).json(); render(); }
function render() {
  const ul = document.getElementById('list');
  ul.replaceChildren(...todos.map(t => {
    const li = document.createElement('li');
    li.textContent = (t.done ? '[x] ' : '[ ] ') + t.title;      // textContent: no XSS
    li.onclick = async () => { await fetch(`/api/todos/${t.id}/toggle`, { method: 'PUT' }); load(); };
    const del = document.createElement('button');
    del.textContent = 'delete';
    del.onclick = async e => { e.stopPropagation(); await fetch(`/api/todos/${t.id}`, { method: 'DELETE' }); load(); };
    li.append(' ', del);
    return li;
  }));
}
document.getElementById('f').onsubmit = async e => {
  e.preventDefault();
  const res = await fetch('/api/todos', { method: 'POST', headers: { 'Content-Type': 'application/json' },
                                          body: JSON.stringify({ title: document.getElementById('title').value }) });
  document.getElementById('err').textContent = res.ok ? '' : (await res.json()).error;
  e.target.reset(); load();
};
load();
/* React version of the list:
   function TodoList({ todos, onToggle }) {
     return <ul>{todos.map(t => <li key={t.id} onClick={() => onToggle(t.id)}>{t.done ? '[x] ' : '[ ] '}{t.title}</li>)}</ul>;
   }
   Angular version: <li *ngFor=""let t of todos"" (click)=""toggle(t.id)"">{{ t.title }}</li> with HttpClient.get('/api/todos') */
</script>
</body></html>
";
}
