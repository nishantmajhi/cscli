// Course: CSC378 NET Centric Computing
// Unit 5: Working with Database - ADO.NET basics: Adapter classes, DataSet
// Disconnected mode: SqlDataAdapter.Fill loads rows into a DataSet/DataTable,
// rows are filtered, sorted (DataView), added, edited and deleted in memory,
// then SqlCommandBuilder generates INSERT/UPDATE/DELETE and Update() saves them.
// Needs SQL Server with the Students table from nc_adonet_connection_command.cs.
// Build: dotnet new console; dotnet add package Microsoft.Data.SqlClient --version 5.2.2; dotnet run
// Create database CollegeDb first (see nc_adonet_connection_command.cs). (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Data;
using Microsoft.Data.SqlClient;

class AdoNetDataAdapterDataSet
{
    const string ConnectionString =
        "Server=(localdb)\\MSSQLLocalDB;Database=CollegeDb;Trusted_Connection=True;TrustServerCertificate=True";

    static void Print(DataTable t)
    {
        foreach (DataRow row in t.Rows)
            if (row.RowState != DataRowState.Deleted)
                Console.WriteLine("  {0,3} {1,-10} {2,-6} {3}", row["Id"], row["Name"], row["Program"], row["Marks"]);
    }

    static void Main()
    {
        var conn = new SqlConnection(ConnectionString);
        var adapter = new SqlDataAdapter("SELECT Id, Name, Program, Marks FROM Students", conn);
        var builder = new SqlCommandBuilder(adapter);         // auto-generates Insert/Update/Delete commands
        adapter.MissingSchemaAction = MissingSchemaAction.AddWithKey;   // load primary key info

        var ds = new DataSet("College");
        adapter.Fill(ds, "Students");                          // opens and closes the connection itself
        DataTable students = ds.Tables["Students"];
        Console.WriteLine("Loaded {0} rows, connection now {1}", students.Rows.Count, conn.State);
        Print(students);

        // Work offline
        DataRow[] good = students.Select("Marks >= 75", "Marks DESC");
        Console.WriteLine("\nSelect(\"Marks >= 75\"): " + good.Length + " rows");

        var view = new DataView(students) { RowFilter = "Program = 'CSIT'", Sort = "Name ASC" };
        Console.WriteLine("DataView CSIT sorted by name:");
        foreach (DataRowView rv in view) Console.WriteLine("  " + rv["Name"]);

        DataRow newRow = students.NewRow();
        newRow["Name"] = "Elina"; newRow["Program"] = "CSIT"; newRow["Marks"] = 83;
        students.Rows.Add(newRow);                             // RowState = Added

        if (students.Rows.Count > 0) students.Rows[0]["Marks"] = 99;   // RowState = Modified
        if (students.Rows.Count > 1) students.Rows[1].Delete();        // RowState = Deleted

        DataTable changes = students.GetChanges();
        Console.WriteLine("\nPending changes: " + (changes == null ? 0 : changes.Rows.Count));

        // Reconnect briefly and push all changes to the database
        int saved = adapter.Update(ds, "Students");
        Console.WriteLine("Rows saved by adapter.Update: " + saved);
        Console.WriteLine("Generated UPDATE: " + builder.GetUpdateCommand().CommandText);

        // A DataTable can also be built by hand (no database at all)
        var marks = new DataTable("Marks");
        marks.Columns.Add("Subject", typeof(string));
        marks.Columns.Add("Score", typeof(int));
        marks.Rows.Add("NCC", 80); marks.Rows.Add("AI", 72);
        Console.WriteLine("Computed SUM(Score) = " + marks.Compute("SUM(Score)", ""));
        Print(students);
    }
}
