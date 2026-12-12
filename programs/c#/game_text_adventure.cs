// Course: CSC479 Game Technology
// Unit 1: Working with Dramatic Elements - premise, character, story, world building
// A data-driven text adventure: the world (rooms, exits, items) is data, the
// premise and goal frame the story, and a locked door plus a key create a
// simple dramatic arc (challenge -> discovery -> resolution).
// Commands: look, go <dir>, take <item>, inventory, quit. Reads stdin; with no
// input it plays a scripted walkthrough.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;
using System.Linq;

class Room
{
    public string Name = "", Description = "";
    public Dictionary<string, string> Exits = new();   // direction -> room key
    public List<string> Items = new();
    public string? LockedExit;                          // direction that needs the key
}

class Adventure
{
    static readonly Dictionary<string, Room> World = new()
    {
        ["gate"] = new Room { Name = "Campus Gate", Description = "Exam results are posted inside the old library tonight.",
                              Exits = { ["north"] = "yard" } },
        ["yard"] = new Room { Name = "Courtyard", Description = "Lamps flicker. The library looms to the east; the canteen is west.",
                              Exits = { ["south"] = "gate", ["east"] = "library", ["west"] = "canteen" }, LockedExit = "east" },
        ["canteen"] = new Room { Name = "Canteen", Description = "The night guard dozes over cold tea.",
                                 Exits = { ["east"] = "yard" }, Items = { "key", "momo" } },
        ["library"] = new Room { Name = "Old Library", Description = "The notice board glows: you passed every subject!",
                                 Exits = { ["west"] = "yard" } },
    };

    static void Main()
    {
        Console.WriteLine("PREMISE: You must read your results before the campus closes.\n");
        var inventory = new List<string>();
        string here = "gate";
        int moves = 0;
        var script = new Queue<string>(new[] { "look", "go north", "go east", "go west", "take key", "take momo",
                                               "inventory", "go east", "go east" });
        bool scripted = Console.IsInputRedirected && Console.In.Peek() == -1;
        Describe(World[here]);

        while (true)
        {
            Console.Write("> ");
            string? line = scripted ? (script.Count > 0 ? script.Dequeue() : null) : Console.ReadLine();
            if (line == null) break;
            if (scripted) Console.WriteLine(line);
            var words = line.Trim().ToLower().Split(' ', 2, StringSplitOptions.RemoveEmptyEntries);
            if (words.Length == 0) continue;
            string verb = words[0], noun = words.Length > 1 ? words[1] : "";
            Room room = World[here];
            moves++;

            switch (verb)
            {
                case "look": Describe(room); break;
                case "inventory": Console.WriteLine(inventory.Any() ? "You carry: " + string.Join(", ", inventory) : "Empty pockets."); break;
                case "take" when room.Items.Remove(noun):
                    inventory.Add(noun); Console.WriteLine($"Taken: {noun}."); break;
                case "take": Console.WriteLine("Nothing like that here."); break;
                case "go" when room.Exits.TryGetValue(noun, out string? next):
                    if (room.LockedExit == noun && !inventory.Contains("key"))
                    { Console.WriteLine("The library door is locked. (challenge)"); break; }
                    if (room.LockedExit == noun) { Console.WriteLine("The key turns with a click. (discovery)"); room.LockedExit = null; }
                    here = next;
                    Describe(World[here]);
                    break;
                case "go": Console.WriteLine("You can't go that way."); break;
                case "quit": return;
                default: Console.WriteLine("Try: look, go <dir>, take <item>, inventory, quit"); break;
            }
            if (here == "library")
            {
                Console.WriteLine($"\nTHE END (resolution) - finished in {moves} moves.");
                return;
            }
        }
    }

    static void Describe(Room r)
    {
        Console.WriteLine($"== {r.Name} ==\n{r.Description}");
        if (r.Items.Any()) Console.WriteLine("You see: " + string.Join(", ", r.Items));
        Console.WriteLine("Exits: " + string.Join(", ", r.Exits.Keys));
    }
}
