// Course: CSC378 NET Centric Computing
// Unit 8: Common Vulnerabilities - SQL Injection attacks (a real database)
// Runs the same login check two ways against a SQLite database: by string
// concatenation (the attack strings log in without a password and even drop a
// table) and with parameters (the attack is just an unusual user name).
// Build: dotnet new console -o Demo; cd Demo; dotnet add package Microsoft.Data.Sqlite;
//        copy this file over Program.cs; dotnet run   (.NET 6+; see also nc_sql_injection_demo.cs)
using System;
using Microsoft.Data.Sqlite;

class SqlInjectionSqlite
{
    static SqliteConnection Setup()
    {
        var conn = new SqliteConnection("Data Source=:memory:");   // in-memory DB, gone when closed
        conn.Open();
        var cmd = conn.CreateCommand();
        cmd.CommandText = @"CREATE TABLE Users (UserName TEXT, Password TEXT);
                            INSERT INTO Users VALUES ('admin', 'S3cret!'), ('ram', 'ram123');
                            CREATE TABLE Marks (Roll INTEGER, Mark INTEGER);
                            INSERT INTO Marks VALUES (1, 80);";
        cmd.ExecuteNonQuery();
        return conn;
    }

    // VULNERABLE: user input becomes part of the SQL text
    static bool LoginUnsafe(SqliteConnection conn, string user, string pass)
    {
        var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT COUNT(*) FROM Users WHERE UserName = '" + user +
                          "' AND Password = '" + pass + "'";
        Console.WriteLine("    SQL: " + cmd.CommandText);
        try { return (long)cmd.ExecuteScalar()! > 0; }
        catch (SqliteException e) { Console.WriteLine("    DB error: " + e.SqliteErrorCode); return false; }
    }

    // SAFE: the SQL text is fixed; input travels separately as parameter values
    static bool LoginSafe(SqliteConnection conn, string user, string pass)
    {
        var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT COUNT(*) FROM Users WHERE UserName = $u AND Password = $p";
        cmd.Parameters.AddWithValue("$u", user);
        cmd.Parameters.AddWithValue("$p", pass);
        return (long)cmd.ExecuteScalar()! > 0;
    }

    static bool TableExists(SqliteConnection conn, string name)
    {
        var cmd = conn.CreateCommand();
        cmd.CommandText = "SELECT COUNT(*) FROM sqlite_master WHERE type = 'table' AND name = $n";
        cmd.Parameters.AddWithValue("$n", name);
        return (long)cmd.ExecuteScalar()! > 0;
    }

    static void Main()
    {
        var attempts = new[]
        {
            ("ram", "ram123"),                        // genuine login
            ("ram", "wrong"),                         // wrong password
            ("admin' --", "anything"),                // comment out the password check
            ("x", "' OR '1'='1"),                     // always-true condition
        };

        using (var conn = Setup())
        {
            foreach (var (u, p) in attempts)
            {
                Console.WriteLine($"Login user=[{u}] pass=[{p}]");
                Console.WriteLine($"  unsafe -> {(LoginUnsafe(conn, u, p) ? "LOGGED IN" : "rejected")}");
                Console.WriteLine($"  safe   -> {(LoginSafe(conn, u, p) ? "LOGGED IN" : "rejected")}");
            }
        }

        // Stacked statement: SQLite's ExecuteScalar runs every statement in the text
        Console.WriteLine("\nPassword = \"'; DROP TABLE Marks; --\"");
        using (var conn = Setup())
        {
            LoginUnsafe(conn, "x", "'; DROP TABLE Marks; --");
            Console.WriteLine($"  after unsafe query, Marks table exists: {TableExists(conn, "Marks")}");
        }
        using (var conn = Setup())
        {
            LoginSafe(conn, "x", "'; DROP TABLE Marks; --");
            Console.WriteLine($"  after safe query,   Marks table exists: {TableExists(conn, "Marks")}");
        }
        Console.WriteLine("\nDefence: parameters (or EF Core LINQ / FromSqlInterpolated), least-privilege DB login,");
        Console.WriteLine("validate input, never show raw database errors to users, store password hashes only.");
    }
}
