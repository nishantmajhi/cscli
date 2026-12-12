// Course: CSC378 NET Centric Computing
// Unit 5: Working with Database - ADO.NET basics with a file database (no server needed)
// The same Connection / Command / Reader pattern as the SqlClient programs, using
// the SQLite provider: parameters, ExecuteNonQuery/Scalar/Reader, a transaction,
// and loading a reader into a disconnected DataTable. Creates college.db.
// Build: dotnet new console -o Demo; cd Demo; dotnet add package Microsoft.Data.Sqlite;
//        copy this file over Program.cs; dotnet run   (.NET 6+)
// SQL Server instead: Microsoft.Data.SqlClient, SqlConnection("Server=(localdb)\\MSSQLLocalDB;
//   Database=CollegeDb;Trusted_Connection=True;TrustServerCertificate=True"), SqlCommand, SqlDataReader.
using System;
using System.Data;
using Microsoft.Data.Sqlite;

class AdoNetSqlite
{
    const string ConnectionString = "Data Source=college.db";

    static void Main()
    {
        // using: the connection is closed (returned to the pool) even if an exception occurs
        using var conn = new SqliteConnection(ConnectionString);
        conn.Open();
        Console.WriteLine($"Connection state: {conn.State}, SQLite {conn.ServerVersion}");

        // ---------- Command: DDL with ExecuteNonQuery ----------
        using (var cmd = conn.CreateCommand())
        {
            cmd.CommandText = @"DROP TABLE IF EXISTS Students;
                                CREATE TABLE Students (
                                    Id      INTEGER PRIMARY KEY AUTOINCREMENT,
                                    Name    TEXT NOT NULL,
                                    Program TEXT NOT NULL,
                                    Marks   INTEGER)";
            cmd.ExecuteNonQuery();
        }

        // ---------- INSERT with parameters, inside a transaction ----------
        using (var tx = conn.BeginTransaction())
        {
            var insert = conn.CreateCommand();
            insert.Transaction = tx;
            insert.CommandText = "INSERT INTO Students (Name, Program, Marks) VALUES ($name, $program, $marks)";
            var pName = insert.Parameters.Add("$name", SqliteType.Text);
            var pProgram = insert.Parameters.Add("$program", SqliteType.Text);
            var pMarks = insert.Parameters.Add("$marks", SqliteType.Integer);

            var rows = new (string, string, object)[]
            {
                ("Asha", "CSIT", 78), ("Bikash", "BIT", 64), ("Chandani", "CSIT", 91), ("Dipesh", "CSIT", DBNull.Value)
            };
            foreach (var (name, program, marks) in rows)
            {
                pName.Value = name; pProgram.Value = program; pMarks.Value = marks;   // reuse the prepared command
                insert.ExecuteNonQuery();
            }
            tx.Commit();                                       // all four rows or none
            Console.WriteLine($"Inserted {rows.Length} rows in one transaction");
        }

        // ---------- ExecuteScalar: a single value ----------
        using (var count = conn.CreateCommand())
        {
            count.CommandText = "SELECT COUNT(*) FROM Students WHERE Program = $p";
            count.Parameters.AddWithValue("$p", "CSIT");
            long n = (long)count.ExecuteScalar()!;
            Console.WriteLine($"CSIT students (ExecuteScalar): {n}");
        }

        // ---------- UPDATE: rows affected ----------
        using (var update = conn.CreateCommand())
        {
            update.CommandText = "UPDATE Students SET Marks = Marks + 5 WHERE Marks < $limit";
            update.Parameters.AddWithValue("$limit", 70);
            Console.WriteLine($"Grace marks given to {update.ExecuteNonQuery()} student(s)");
        }

        // ---------- DataReader: forward-only, read-only ----------
        using (var select = conn.CreateCommand())
        {
            select.CommandText = "SELECT Id, Name, Program, Marks FROM Students ORDER BY Name";
            using SqliteDataReader r = select.ExecuteReader();
            Console.WriteLine("DataReader rows:");
            while (r.Read())
            {
                int id = r.GetInt32(0);                                   // by ordinal
                string name = r.GetString(r.GetOrdinal("Name"));          // by column name
                string marks = r.IsDBNull(3) ? "absent" : r.GetInt32(3).ToString();   // NULL check
                Console.WriteLine($"  {id} {name,-9} {r["Program"],-5} {marks}");
            }
        }

        // ---------- Disconnected: load the rows into a DataTable ----------
        var table = new DataTable("Students");
        using (var select = conn.CreateCommand())
        {
            select.CommandText = "SELECT Name, Marks FROM Students";
            using var r = select.ExecuteReader();
            table.Load(r);                                   // (SQL Server: SqlDataAdapter.Fill(dataSet))
        }
        conn.Close();
        Console.WriteLine($"DataTable has {table.Rows.Count} rows, connection now {conn.State}");
        foreach (DataRow row in table.Select("Marks >= 75", "Marks DESC"))
            Console.WriteLine($"  topper: {row["Name"]} {row["Marks"]}");
    }
}
