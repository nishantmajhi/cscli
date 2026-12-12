// Course: CSC378 NET Centric Computing
// Unit 5: Working with Database - ADO.NET: transactions
// A fund transfer done as one SqlTransaction: both UPDATEs commit together or
// are rolled back together if anything fails (atomicity).
// Needs SQL Server. Build: dotnet new console; dotnet add package Microsoft.Data.SqlClient --version 5.2.2; dotnet run
// Create database CollegeDb first (see nc_adonet_connection_command.cs). (.NET 6+)
using System;
using Microsoft.Data.SqlClient;

class AdoNetTransaction
{
    const string ConnectionString =
        "Server=(localdb)\\MSSQLLocalDB;Database=CollegeDb;Trusted_Connection=True;TrustServerCertificate=True";

    static void Transfer(SqlConnection conn, int from, int to, decimal amount)
    {
        using (SqlTransaction tx = conn.BeginTransaction())
        {
            try
            {
                var debit = new SqlCommand(
                    "UPDATE Accounts SET Balance = Balance - @amt WHERE Id = @id AND Balance >= @amt", conn, tx);
                debit.Parameters.AddWithValue("@amt", amount);
                debit.Parameters.AddWithValue("@id", from);
                if (debit.ExecuteNonQuery() != 1)
                    throw new InvalidOperationException("Insufficient balance or unknown account " + from);

                var credit = new SqlCommand("UPDATE Accounts SET Balance = Balance + @amt WHERE Id = @id", conn, tx);
                credit.Parameters.AddWithValue("@amt", amount);
                credit.Parameters.AddWithValue("@id", to);
                if (credit.ExecuteNonQuery() != 1)
                    throw new InvalidOperationException("Unknown account " + to);

                tx.Commit();
                Console.WriteLine("Transferred {0} from {1} to {2}: COMMITTED", amount, from, to);
            }
            catch (Exception ex)
            {
                tx.Rollback();
                Console.WriteLine("Transfer of {0} failed ({1}): ROLLED BACK", amount, ex.Message);
            }
        }
    }

    static void ShowBalances(SqlConnection conn)
    {
        using (var r = new SqlCommand("SELECT Id, Owner, Balance FROM Accounts", conn).ExecuteReader())
            while (r.Read()) Console.WriteLine("  {0} {1,-6} {2}", r[0], r[1], r[2]);
    }

    static void Main()
    {
        using (var conn = new SqlConnection(ConnectionString))
        {
            conn.Open();
            new SqlCommand(@"IF OBJECT_ID('Accounts') IS NOT NULL DROP TABLE Accounts;
                CREATE TABLE Accounts(Id INT PRIMARY KEY, Owner NVARCHAR(30), Balance DECIMAL(12,2));
                INSERT INTO Accounts VALUES (1,'Ram',5000),(2,'Sita',1000);", conn).ExecuteNonQuery();
            ShowBalances(conn);
            Transfer(conn, 1, 2, 1500m);    // succeeds
            Transfer(conn, 2, 1, 9000m);    // fails: not enough money
            Transfer(conn, 1, 99, 100m);    // fails after the debit: rollback undoes it
            ShowBalances(conn);
        }
    }
}
