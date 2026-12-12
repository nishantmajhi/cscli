// Course: CSC378 NET Centric Computing
// Unit 5: Working with Database - ADO.NET basics: Reader class
// SqlDataReader gives fast, forward-only, read-only access (connected mode):
// reading by ordinal and by column name, typed getters, handling DBNull,
// a parameterized search, multiple result sets, and calling a stored procedure.
// Needs SQL Server with the Students table from nc_adonet_connection_command.cs.
// Build: dotnet new console; dotnet add package Microsoft.Data.SqlClient --version 5.2.2; dotnet run
// Create database CollegeDb first (see nc_adonet_connection_command.cs). (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Data;
using Microsoft.Data.SqlClient;

class AdoNetDataReader
{
    const string ConnectionString =
        "Server=(localdb)\\MSSQLLocalDB;Database=CollegeDb;Trusted_Connection=True;TrustServerCertificate=True";

    static void Main()
    {
        using (var conn = new SqlConnection(ConnectionString))
        {
            conn.Open();

            Console.WriteLine("All students:");
            using (var cmd = new SqlCommand("SELECT Id, Name, Program, Marks FROM Students ORDER BY Marks DESC", conn))
            using (SqlDataReader r = cmd.ExecuteReader())
            {
                Console.WriteLine("  Columns: " + r.FieldCount + ", has rows: " + r.HasRows);
                while (r.Read())                                    // advance to next row
                {
                    int id = r.GetInt32(0);                          // by ordinal, typed
                    string name = r["Name"].ToString();              // by column name
                    string program = r.IsDBNull(2) ? "(none)" : r.GetString(2);   // NULL check
                    int marks = r.GetInt32(r.GetOrdinal("Marks"));
                    Console.WriteLine("  {0,3} {1,-10} {2,-6} {3}", id, name, program, marks);
                }
            }   // reader must be closed before the connection runs another command

            Console.WriteLine("\nSearch by name prefix 'A':");
            using (var cmd = new SqlCommand("SELECT Name, Marks FROM Students WHERE Name LIKE @p + '%'", conn))
            {
                cmd.Parameters.Add("@p", SqlDbType.NVarChar, 50).Value = "A";
                using (var r = cmd.ExecuteReader())
                    while (r.Read()) Console.WriteLine("  " + r["Name"] + " - " + r["Marks"]);
            }

            Console.WriteLine("\nTwo result sets in one command:");
            using (var cmd = new SqlCommand("SELECT COUNT(*) FROM Students; SELECT MAX(Marks) FROM Students", conn))
            using (var r = cmd.ExecuteReader())
            {
                r.Read(); Console.WriteLine("  count = " + r.GetInt32(0));
                r.NextResult();                                     // move to the second result set
                r.Read(); Console.WriteLine("  max   = " + r.GetInt32(0));
            }

            // Stored procedure (created here if missing)
            new SqlCommand(@"IF OBJECT_ID('GetTopStudents') IS NULL
                EXEC('CREATE PROCEDURE GetTopStudents @min INT AS
                      SELECT Name, Marks FROM Students WHERE Marks >= @min')", conn).ExecuteNonQuery();
            Console.WriteLine("\nStored procedure GetTopStudents(@min = 75):");
            using (var cmd = new SqlCommand("GetTopStudents", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@min", 75);
                using (var r = cmd.ExecuteReader())
                    while (r.Read()) Console.WriteLine("  " + r.GetString(0) + " " + r.GetInt32(1));
            }
        }
    }
}
