// Course: CSC479 Game Technology
// Unit 1: Working with Formal Elements - players, objectives, procedures, rules,
// resources, conflict, boundaries and outcome
// Snakes and Ladders as a digital prototype, with each formal element marked in
// the code. Changing one rule (e.g. exact roll to finish) changes game length,
// which the program measures over many simulated games (Unit 2 balancing).
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;
using System.Linq;

class SnakesAndLadders
{
    // BOUNDARIES: a board of 100 squares; the game exists only inside it
    const int Goal = 100;
    // RULES that define objects: ladder bottoms/snake heads and where they lead
    static readonly Dictionary<int, int> Jumps = new()
    {
        [4] = 14, [9] = 31, [20] = 38, [28] = 84, [40] = 59, [63] = 81, [71] = 91,   // ladders
        [17] = 7, [54] = 34, [62] = 19, [64] = 60, [87] = 24, [93] = 73, [99] = 78   // snakes (CONFLICT)
    };

    // returns (winner index, number of rounds); print = narrate the game
    static (int winner, int rounds) Play(int players, bool exactFinish, Random dice, bool print)
    {
        var position = new int[players];                     // PLAYERS and their state
        for (int round = 1; ; round++)
        {
            for (int p = 0; p < players; p++)                // PROCEDURE: take turns, roll, move
            {
                int roll = dice.Next(1, 7);                  // RESOURCE-free chance element
                int target = position[p] + roll;
                if (target > Goal)
                    target = exactFinish ? position[p] : Goal;   // RULE variant: need the exact roll?
                string note = "";
                if (Jumps.TryGetValue(target, out int to))
                {
                    note = to > target ? $", ladder up to {to}" : $", snake down to {to}";
                    target = to;
                }
                if (print) Console.WriteLine($"  round {round,2} player {p + 1}: {position[p],3} + {roll} = {position[p] + roll,3}{note}");
                position[p] = target;
                if (target == Goal) return (p, round);       // OBJECTIVE reached -> OUTCOME
            }
        }
    }

    static void Main()
    {
        Console.WriteLine("One narrated game (2 players, exact roll needed to finish):");
        var (w, r) = Play(2, true, new Random(11), true);
        Console.WriteLine($"OUTCOME: player {w + 1} wins after {r} rounds\n");

        var rng = new Random(1);
        foreach (bool exact in new[] { false, true })
        {
            var results = Enumerable.Range(0, 10000).Select(_ => Play(2, exact, rng, false)).ToList();
            double firstWins = results.Count(x => x.winner == 0) / 100.0;
            Console.WriteLine($"Rule exactFinish={exact,-5}: average {results.Average(x => x.rounds):F1} rounds, " +
                              $"longest {results.Max(x => x.rounds)}, first player wins {firstWins:F1}%");
        }
        Console.WriteLine("Pure chance keeps the first-move advantage tiny; in skill games it is larger and designers fix it with turn-order rules.");
    }
}
