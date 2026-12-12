// Course: CSC378 NET Centric Computing
// Unit 6: State Management on ASP.NET Core Application
// HTTP is stateless; this controller shows each way to keep state:
// server-side - Session, TempData, HttpContext.Items, IMemoryCache;
// client-side - Cookies, Query Strings, Hidden Fields (view:
// programs/razor/nc_state_management.cshtml -> Views/State/Wizard.cshtml).
// Setup (Program.cs): builder.Services.AddDistributedMemoryCache(); builder.Services.AddSession(o =>
//   { o.IdleTimeout = TimeSpan.FromMinutes(20); o.Cookie.HttpOnly = true; o.Cookie.IsEssential = true; });
//   builder.Services.AddMemoryCache();  ...  app.UseSession();  (after UseRouting, before MapControllerRoute)
// Browse /State/Counter, /State/SetCookie, /State/Products?page=2, /State/Wizard  (ASP.NET Core 6+)
using System;
using System.Collections.Generic;
using System.Text.Json;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Caching.Memory;

namespace College.Controllers
{
    public class CartItem { public string Product { get; set; } = ""; public int Qty { get; set; } }

    public class StateController : Controller
    {
        private readonly IMemoryCache cache;
        public StateController(IMemoryCache cache) { this.cache = cache; }

        // ---------- Session: per-user data stored on the server, keyed by a session cookie ----------
        public IActionResult Counter()
        {
            int count = (HttpContext.Session.GetInt32("Visits") ?? 0) + 1;
            HttpContext.Session.SetInt32("Visits", count);
            HttpContext.Session.SetString("LastVisit", DateTime.Now.ToString("T"));
            return Content($"Visits this session: {count}, session id {HttpContext.Session.Id[..8]}...");
        }

        // complex objects are stored as JSON strings
        public IActionResult AddToCart(string product = "Pen")
        {
            var json = HttpContext.Session.GetString("Cart");
            var cart = json == null ? new List<CartItem>() : JsonSerializer.Deserialize<List<CartItem>>(json)!;
            cart.Add(new CartItem { Product = product, Qty = 1 });
            HttpContext.Session.SetString("Cart", JsonSerializer.Serialize(cart));
            return Content($"Cart has {cart.Count} item(s)");
        }

        public IActionResult Logout()
        {
            HttpContext.Session.Clear();
            return Content("Session cleared");
        }

        // ---------- TempData: survives exactly one redirect (stored in a cookie or session) ----------
        public IActionResult Save()
        {
            TempData["Flash"] = "Record saved at " + DateTime.Now.ToString("T");
            return RedirectToAction(nameof(AfterSave));
        }
        public IActionResult AfterSave()
        {
            string msg = TempData["Flash"] as string ?? "(already read)";   // reading marks it for deletion
            // TempData.Keep("Flash") would keep it for one more request; TempData.Peek reads without marking
            return Content(msg);
        }

        // ---------- HttpContext.Items: data shared by middleware and action during ONE request ----------
        public IActionResult Items()
        {
            HttpContext.Items["RequestStart"] = DateTime.UtcNow;            // usually set by a middleware
            var start = (DateTime)HttpContext.Items["RequestStart"]!;
            return Content($"Items lives only for this request (started {start:O})");
        }

        // ---------- IMemoryCache: application-wide data shared by all users ----------
        public IActionResult Rates()
        {
            var rates = cache.GetOrCreate("ExchangeRates", entry =>
            {
                entry.AbsoluteExpirationRelativeToNow = TimeSpan.FromSeconds(30);
                return new { USD = 133.5m, INR = 1.6m, LoadedAt = DateTime.Now.ToString("T") };  // e.g. slow API call
            });
            return Json(rates);
        }

        // ---------- Cookies: small data stored in the browser and sent with every request ----------
        public IActionResult SetCookie(string theme = "dark")
        {
            Response.Cookies.Append("Theme", theme, new CookieOptions
            {
                Expires = DateTimeOffset.Now.AddDays(30),   // persistent cookie (omit for session cookie)
                HttpOnly = true,                            // not readable by JavaScript
                Secure = true,                              // HTTPS only
                SameSite = SameSiteMode.Lax
            });
            return Content($"Cookie Theme={theme} set");
        }
        public IActionResult ReadCookie()
            => Content("Theme cookie: " + (Request.Cookies["Theme"] ?? "(not set)"));
        public IActionResult DeleteCookie()
        {
            Response.Cookies.Delete("Theme");
            return Content("Cookie deleted");
        }

        // ---------- Query string: state in the URL (bookmarkable, visible, small) ----------
        // /State/Products?page=2&sort=price
        public IActionResult Products(int page = 1, string sort = "name")
        {
            string next = Url.Action(nameof(Products), new { page = page + 1, sort })!;
            return Content($"Page {page} sorted by {sort}. Next page link: {next}  (raw: {Request.QueryString})");
        }

        // ---------- Hidden fields: state carried inside a form between posts ----------
        [HttpGet]
        public IActionResult Wizard() => View(new WizardModel { Step = 1 });

        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult Wizard(WizardModel model)
        {
            model.Step++;                                   // values from earlier steps arrive via hidden inputs
            ModelState.Clear();                             // let the view show the updated Step value
            return View(model);
        }
    }

    public class WizardModel
    {
        public int Step { get; set; }
        public string? Name { get; set; }
        public string? Program { get; set; }
    }
}
