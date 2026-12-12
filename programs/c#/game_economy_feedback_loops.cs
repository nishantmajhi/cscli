// Course: CSC479 Game Technology
// Unit 1: Working with System Dynamics - games as systems, feedback loops, tuning
// A tiny farm economy: gold buys farms, farms produce gold. With no limit this
// is a positive (reinforcing) feedback loop and the leader runs away; an
// upkeep cost that grows with size adds negative (balancing) feedback. A
// catch-up bonus for the trailing player is a classic tuning technique.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class Economy
{
    class Player
    {
        public string Name = ""; public double Gold; public int Farms;
        public override string ToString() => $"{Name}: {Farms,3} farms {Gold,8:F0} gold";
    }

    // one simulation with the given rules; returns the leader/trailer ratio of farms
    static double Simulate(string title, double upkeepPerFarmSquared, double catchUpBonus, bool print)
    {
        const double FarmCost = 50, IncomePerFarm = 10;
        var a = new Player { Name = "Leader ", Gold = 60, Farms = 1 };    // tiny head start
        var b = new Player { Name = "Trailer", Gold = 40, Farms = 1 };
        if (print) Console.WriteLine($"--- {title} ---");

        for (int turn = 1; turn <= 30; turn++)
        {
            foreach (var p in new[] { a, b })
            {
                var other = p == a ? b : a;
                double income = p.Farms * IncomePerFarm;
                double upkeep = upkeepPerFarmSquared * p.Farms * p.Farms;          // grows faster than income
                double bonus = p.Farms < other.Farms ? catchUpBonus * (other.Farms - p.Farms) : 0;
                p.Gold += income - upkeep + bonus;
                while (p.Gold >= FarmCost) { p.Gold -= FarmCost; p.Farms++; }      // greedy reinvestment
            }
            if (print && turn % 6 == 0) Console.WriteLine($"turn {turn,2}: {a} | {b}");
        }
        return (double)Math.Max(a.Farms, b.Farms) / Math.Min(a.Farms, b.Farms);
    }

    static void Main()
    {
        double r1 = Simulate("1. positive feedback only (reinvest everything)", 0, 0, true);
        double r2 = Simulate("2. add negative feedback: upkeep = 0.3 * farms^2", 0.3, 0, true);
        double r3 = Simulate("3. upkeep + catch-up bonus of 8 gold per farm behind", 0.3, 8, true);
        Console.WriteLine($"\nLeader/trailer ratio: {r1:F2} -> {r2:F2} -> {r3:F2}");

        // tuning one variable systematically (what designers do in a spreadsheet)
        Console.WriteLine("\nTuning the upkeep factor:");
        foreach (double k in new[] { 0.0, 0.1, 0.2, 0.3, 0.5, 1.0 })
            Console.WriteLine($"  upkeep {k:F1} -> final ratio {Simulate("", k, 0, false):F2}");
        Console.WriteLine("Positive feedback magnifies early success; negative feedback stabilises the system.");
    }
}
