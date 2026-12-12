// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - enemy navigation with A* pathfinding on a tile grid
// f = g (cost so far) + h (Manhattan-distance heuristic); a priority queue
// always expands the most promising tile. Swamp tiles cost more, so the path
// goes around them when that is cheaper. Prints the map with the path.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;

class AStar
{
    // S start, G goal, # wall, ~ swamp (cost 5), . floor (cost 1)
    static readonly string[] Map =
    {
        "S...#.......",
        ".##.#.####..",
        ".#..#....#..",
        ".#.###.#.#~~",
        "...#...#..~G",
        ".#...#.####.",
        "...#........",
    };

    static int Cost(char c) => c == '~' ? 5 : 1;
    static int Heuristic((int r, int c) a, (int r, int c) b) => Math.Abs(a.r - b.r) + Math.Abs(a.c - b.c);

    static List<(int r, int c)>? FindPath((int r, int c) start, (int r, int c) goal, out int expanded)
    {
        int rows = Map.Length, cols = Map[0].Length;
        var open = new PriorityQueue<(int r, int c), int>();          // ordered by f
        var cameFrom = new Dictionary<(int, int), (int, int)>();
        var g = new Dictionary<(int, int), int> { [start] = 0 };
        var closed = new HashSet<(int, int)>();
        open.Enqueue(start, Heuristic(start, goal));
        expanded = 0;

        while (open.Count > 0)
        {
            var current = open.Dequeue();
            if (!closed.Add(current)) continue;                       // already expanded via a cheaper route
            expanded++;
            if (current == goal)
            {
                var path = new List<(int r, int c)> { current };
                while (cameFrom.TryGetValue(current, out var prev)) { current = prev; path.Add(current); }
                path.Reverse();
                return path;
            }
            foreach (var (dr, dc) in new[] { (-1, 0), (1, 0), (0, -1), (0, 1) })   // 4-way movement
            {
                var next = (r: current.r + dr, c: current.c + dc);
                if (next.r < 0 || next.r >= rows || next.c < 0 || next.c >= cols) continue;
                char tile = Map[next.r][next.c];
                if (tile == '#' || closed.Contains(next)) continue;
                int tentative = g[current] + Cost(tile);
                if (!g.TryGetValue(next, out int old) || tentative < old)
                {
                    g[next] = tentative;
                    cameFrom[next] = current;
                    open.Enqueue(next, tentative + Heuristic(next, goal));
                }
            }
        }
        return null;                                                   // goal unreachable
    }

    static (int, int) Find(char ch)
    {
        for (int r = 0; r < Map.Length; r++)
        {
            int c = Map[r].IndexOf(ch);
            if (c >= 0) return (r, c);
        }
        throw new ArgumentException("missing " + ch);
    }

    static void Main()
    {
        var start = Find('S'); var goal = Find('G');
        var path = FindPath(start, goal, out int expanded);
        if (path == null) { Console.WriteLine("No path"); return; }

        int cost = 0;
        for (int i = 1; i < path.Count; i++) cost += Cost(Map[path[i].r][path[i].c]);
        Console.WriteLine($"Path length {path.Count - 1} steps, cost {cost}, tiles expanded {expanded}");

        var grid = Array.ConvertAll(Map, row => row.ToCharArray());
        foreach (var (r, c) in path)
            if (grid[r][c] == '.' || grid[r][c] == '~') grid[r][c] = '*';
        foreach (var row in grid) Console.WriteLine("  " + new string(row));
        Console.WriteLine("Legend: S start, G goal, # wall, ~ swamp (cost 5), * path");
    }
}
