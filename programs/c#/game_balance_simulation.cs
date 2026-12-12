// Course: CSC479 Game Technology
// Unit 2: Functionality, Completeness and Balance - techniques for balancing your game
// Monte Carlo playtesting by computer: simulate thousands of duels between
// three character classes to find win rates, tune one number, and simulate
// again. Also checks an intransitive (rock-paper-scissors) design and the
// dice probabilities behind a 2d6 roll.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;
using System.Linq;

record Fighter(string Name, int Health, int MinDamage, int MaxDamage, double HitChance);

class Balance
{
    static readonly Random Rng = new Random(42);          // fixed seed: repeatable results

    // one duel, attackers alternate; returns true if a wins
    static bool Duel(Fighter a, Fighter b)
    {
        int ha = a.Health, hb = b.Health;
        bool aTurn = Rng.Next(2) == 0;                     // random first move
        while (ha > 0 && hb > 0)
        {
            var (att, def) = aTurn ? (a, b) : (b, a);
            if (Rng.NextDouble() < att.HitChance)
            {
                int dmg = Rng.Next(att.MinDamage, att.MaxDamage + 1);
                if (aTurn) hb -= dmg; else ha -= dmg;
            }
            aTurn = !aTurn;
        }
        return ha > 0;
    }

    static void Table(List<Fighter> f, int games)
    {
        Console.Write("            ");
        foreach (var c in f) Console.Write($"{c.Name,9}");
        Console.WriteLine("   overall");
        foreach (var a in f)
        {
            Console.Write($"{a.Name,-12}");
            int total = 0, played = 0;
            foreach (var b in f)
            {
                if (a == b) { Console.Write("        -"); continue; }
                int wins = Enumerable.Range(0, games).Count(_ => Duel(a, b));
                total += wins; played += games;
                Console.Write($"{100.0 * wins / games,8:F1}%");
            }
            Console.WriteLine($"{100.0 * total / played,9:F1}%");
        }
    }

    static void Main()
    {
        const int games = 5000;
        var classes = new List<Fighter>
        {
            new("Warrior", 120, 8, 12, 0.80),
            new("Archer", 80, 10, 16, 0.85),
            new("Mage", 70, 15, 25, 0.70),
        };
        Console.WriteLine($"Version 1 win rates ({games} duels per pair, row beats column):");
        Table(classes, games);

        // tuning: buff the weakest class a little (change ONE number at a time), then re-test
        classes[1] = classes[1] with { Health = 88 };      // try 95: a small change can flip a match-up
        Console.WriteLine("\nVersion 2 after buffing Archer health 80 -> 88:");
        Table(classes, games);

        // intransitive balance: every choice beats one and loses to one
        string[] moves = { "Rock", "Paper", "Scissors" };
        int[,] payoff = { { 0, -1, 1 }, { 1, 0, -1 }, { -1, 1, 0 } };      // row vs column
        Console.WriteLine("\nRock-paper-scissors expected payoff against a random opponent:");
        for (int i = 0; i < 3; i++)
            Console.WriteLine($"  {moves[i],-9}: {Enumerable.Range(0, 3).Average(j => payoff[i, j]):+0.00;-0.00;0.00}  (no dominant strategy)");

        // probability: 2d6 bell curve, used to set the odds of events on a board
        var counts = new int[13];
        for (int d1 = 1; d1 <= 6; d1++) for (int d2 = 1; d2 <= 6; d2++) counts[d1 + d2]++;
        Console.WriteLine("\n2d6 sum probabilities:");
        for (int s = 2; s <= 12; s++)
            Console.WriteLine($"  {s,2}: {counts[s],2}/36 = {counts[s] / 36.0,5:P1} {new string('#', counts[s] * 3)}");
    }
}
