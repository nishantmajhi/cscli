// Course: CSC378 NET Centric Computing
// Unit 5: Working with Database - ADO.NET basics: Connection and Command
// Opens a SqlConnection, then uses SqlCommand with ExecuteNonQuery (CREATE,
// INSERT, UPDATE, DELETE), ExecuteScalar (COUNT/SUM) and parameters.
// Needs SQL Server (e.g. LocalDB or Docker) and NuGet package Microsoft.Data.SqlClient.
// Build: dotnet new console; dotnet add package Microsoft.Data.SqlClient --version 5.2.2; dotnet run
// LocalDB: sqlcmd -S "(localdb)\MSSQLLocalDB" -Q "CREATE DATABASE CollegeDb" first. (.NET 6+; SQLite version: nc_adonet_sqlite.cs)
using System;
using Microsoft.Data.SqlClient;   // older projects: using System.Data.SqlClient;

class AdoNetConnectionCommand
{
    // Normally read from appsettings.json; kept as a constant for the lab.
    const string ConnectionString =
        "Server=(localdb)\\MSSQLLocalDB;Database=CollegeDb;Trusted_Connection=True;TrustServerCertificate=True";

    static void Main()
    {
        // using closes the connection (returns it to the pool) even on exceptions
        using (var conn = new SqlConnection(ConnectionString))
        {
            conn.Open();
            Console.WriteLine("Connection state: " + conn.State + ", server version " + conn.ServerVersion);

            // DDL with ExecuteNonQuery
            var create = new SqlCommand(
                @"IF OBJECT_ID('Students') IS NULL
                  CREATE TABLE Students(Id INT IDENTITY PRIMARY KEY,
                                        Name NVARCHAR(50) NOT NULL,
                                        Program NVARCHAR(20), Marks INT)", conn);
            create.ExecuteNonQuery();

            // INSERT with parameters (never concatenate user input into SQL)
            string[] names = { "Asha", "Bikash", "Chandani" };
            int[] marks = { 78, 64, 91 };
            for (int i = 0; i < names.Length; i++)
            {
                using (var insert = new SqlCommand(
                    "INSERT INTO Students(Name, Program, Marks) VALUES(@name, @program, @marks)", conn))
                {
                    insert.Parameters.AddWithValue("@name", names[i]);
                    insert.Parameters.AddWithValue("@program", "CSIT");
                    insert.Parameters.Add("@marks", System.Data.SqlDbType.Int).Value = marks[i];
                    int rows = insert.ExecuteNonQuery();      // returns rows affected
                    Console.WriteLine("Inserted " + names[i] + " (" + rows + " row)");
                }
            }

            // INSERT returning the new identity value with ExecuteScalar
            var insertId = new SqlCommand(
                "INSERT INTO Students(Name, Program, Marks) OUTPUT INSERTED.Id VALUES(@n, 'BIT', 70)", conn);
            insertId.Parameters.AddWithValue("@n", "Dinesh");
            int newId = (int)insertId.ExecuteScalar();
            Console.WriteLine("New student Id = " + newId);

            // UPDATE and DELETE
            var update = new SqlCommand("UPDATE Students SET Marks = Marks + 5 WHERE Marks < @limit", conn);
            update.Parameters.AddWithValue("@limit", 70);
            Console.WriteLine("Updated rows: " + update.ExecuteNonQuery());

            var delete = new SqlCommand("DELETE FROM Students WHERE Id = @id", conn);
            delete.Parameters.AddWithValue("@id", newId);
            Console.WriteLine("Deleted rows: " + delete.ExecuteNonQuery());

            // ExecuteScalar for single values
            var count = new SqlCommand("SELECT COUNT(*) FROM Students", conn);
            var avg = new SqlCommand("SELECT AVG(CAST(Marks AS FLOAT)) FROM Students", conn);
            Console.WriteLine("Total students: " + (int)count.ExecuteScalar());
            Console.WriteLine("Average marks : " + Convert.ToDouble(avg.ExecuteScalar()).ToString("F2"));
        }
    }
}
