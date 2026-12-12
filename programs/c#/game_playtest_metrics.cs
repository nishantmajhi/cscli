// Course: CSC479 Game Technology
// Unit 2: Playtesting - data gathering, taking notes, basic usability measures
// Analyses a playtest log (one line per event, as written by
// game_playtest_logger.cs in Unity): completion rate per level, average time,
// where players die most (a text heat map), and quit points. These numbers
// tell the designer which level is too hard or confusing.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

record LogEvent(string Tester, int Level, string Kind, double Time, int X);

class PlaytestMetrics
{
    // tester,level,event,seconds,x-position   (event: start, death, complete, quit)
    const string Log = @"
p1,1,start,0,0
p1,1,death,35,42
p1,1,complete,80,100
p1,2,start,0,0
p1,2,death,20,18
p1,2,death,44,19
p1,2,death,70,61
p1,2,complete,150,100
p2,1,start,0,0
p2,1,complete,62,100
p2,2,start,0,0
p2,2,death,15,17
p2,2,death,31,18
p2,2,quit,40,18
p3,1,start,0,0
p3,1,death,22,40
p3,1,death,50,43
p3,1,complete,95,100
p3,2,start,0,0
p3,2,death,25,20
p3,2,death,60,62
p3,2,death,90,63
p3,2,quit,95,63
p4,1,start,0,0
p4,1,complete,70,100
p4,2,start,0,0
p4,2,complete,120,100";

    static void Main()
    {
        var events = Log.Trim().Split('\n').Select(l => l.Trim().Split(','))
            .Select(f => new LogEvent(f[0], int.Parse(f[1]), f[2], double.Parse(f[3], CultureInfo.InvariantCulture), int.Parse(f[4])))
            .ToList();

        Console.WriteLine($"{events.Select(e => e.Tester).Distinct().Count()} testers, {events.Count} events\n");
        foreach (var level in events.GroupBy(e => e.Level).OrderBy(g => g.Key))
        {
            int starts = level.Count(e => e.Kind == "start");
            var completes = level.Where(e => e.Kind == "complete").ToList();
            int deaths = level.Count(e => e.Kind == "death");
            int quits = level.Count(e => e.Kind == "quit");
            Console.WriteLine($"Level {level.Key}: completion {completes.Count}/{starts} ({100.0 * completes.Count / starts:F0}%), " +
                              $"avg time {(completes.Any() ? completes.Average(e => e.Time) : 0):F0} s, " +
                              $"deaths/player {(double)deaths / starts:F1}, quits {quits}");

            // death heat map along the level (buckets of 10 units)
            var buckets = new int[10];
            foreach (var d in level.Where(e => e.Kind == "death")) buckets[Math.Min(d.X / 10, 9)]++;
            Console.WriteLine("  deaths by position: " + string.Join(" ", buckets.Select((n, i) => $"{i * 10}-{i * 10 + 9}:{new string('#', n)}").Where(s => s.Contains('#'))));
            var quitSpots = level.Where(e => e.Kind == "quit").Select(e => e.X).ToList();
            if (quitSpots.Any()) Console.WriteLine("  quit at x = " + string.Join(", ", quitSpots));
        }

        // a simple rule of thumb a designer might apply
        Console.WriteLine("\nFindings:");
        foreach (var level in events.GroupBy(e => e.Level))
        {
            var hot = level.Where(e => e.Kind == "death").GroupBy(e => e.X / 10).OrderByDescending(g => g.Count()).First();
            double completion = (double)level.Count(e => e.Kind == "complete") / level.Count(e => e.Kind == "start");
            if (completion < 0.75)
                Console.WriteLine($"  Level {level.Key}: only {completion:P0} finish; {hot.Count()} deaths at x={hot.Key * 10}-{hot.Key * 10 + 9} - make that obstacle easier or teach it first.");
            else
                Console.WriteLine($"  Level {level.Key}: fine ({completion:P0} finish).");
        }
    }
}
