// Course: CSC378 NET Centric Computing
// Unit 8: Common Vulnerabilities - SQL Injection attacks (concept demo)
// Builds the SQL text an app would send with string concatenation, showing
// how input like  ' OR '1'='1  changes the query's meaning; then shows the
// parameterized form in which input is only ever data. The real ADO.NET and
// EF Core versions are in nc_security_sql_injection.cs.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;

class SqlInjectionDemo
{
    static string UnsafeQuery(string user, string pass)
    {
        // NEVER do this: user input becomes part of the SQL code
        return "SELECT * FROM Users WHERE UserName = '" + user + "' AND Password = '" + pass + "'";
    }

    // Parameterized: the SQL text is fixed; values travel separately to the server
    static KeyValuePair<string, Dictionary<string, object>> SafeQuery(string user, string pass)
    {
        var p = new Dictionary<string, object> { { "@user", user }, { "@pass", pass } };
        return new KeyValuePair<string, Dictionary<string, object>>(
            "SELECT * FROM Users WHERE UserName = @user AND Password = @pass", p);
    }

    static void Main()
    {
        var inputs = new[]
        {
            new[] { "ram", "secret123" },                 // normal user
            new[] { "admin' --", "anything" },            // comments out the password check
            new[] { "x", "' OR '1'='1" },                 // always-true condition
            new[] { "x", "'; DROP TABLE Users; --" },     // stacked query
        };

        foreach (string[] i in inputs)
        {
            Console.WriteLine("Input: user=[{0}] pass=[{1}]", i[0], i[1]);
            Console.WriteLine("  UNSAFE SQL : " + UnsafeQuery(i[0], i[1]));
            var safe = SafeQuery(i[0], i[1]);
            Console.WriteLine("  SAFE SQL   : " + safe.Key);
            foreach (var kv in safe.Value)
                Console.WriteLine("      {0} = \"{1}\" (sent as a value, never parsed as SQL)", kv.Key, kv.Value);
            Console.WriteLine();
        }
        Console.WriteLine("Defences: parameterized queries / EF Core LINQ, least-privilege DB account,");
        Console.WriteLine("input validation, stored procedures with parameters, never show raw DB errors.");
    }
}
