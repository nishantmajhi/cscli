// Course: CSC479 Game Technology
// Unit 1: Working with System Dynamics - enemy behaviour as a finite state machine
// A guard switches between Patrol, Chase, Attack and Flee depending on the
// distance to the player and its own health. Each state has Enter/Update
// logic and explicit transitions; the same structure is used in Unity
// (see game_enemy_patrol_chase.cs) or with an Animator state machine.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

enum EnemyState { Patrol, Chase, Attack, Flee }

class Guard
{
    public EnemyState State { get; private set; } = EnemyState.Patrol;
    public double X;                                  // position on a 1-D corridor
    public int Health = 100;
    readonly double[] waypoints = { 0, 10 };
    int nextWaypoint = 1;

    const double SightRange = 6, AttackRange = 1.5, Speed = 1.0;

    public void Update(double playerX, Action<string> log)
    {
        double distance = Math.Abs(playerX - X);

        // ----- transitions (checked first, most important rule first) -----
        EnemyState next = State switch
        {
            _ when Health < 30 => EnemyState.Flee,
            EnemyState.Patrol when distance <= SightRange => EnemyState.Chase,
            EnemyState.Chase when distance <= AttackRange => EnemyState.Attack,
            EnemyState.Chase when distance > SightRange * 1.5 => EnemyState.Patrol,   // hysteresis: lose sight later
            EnemyState.Attack when distance > AttackRange => EnemyState.Chase,
            _ => State
        };
        if (next != State)
        {
            log($"    {State} -> {next}");
            State = next;                                 // (Enter actions would run here)
        }

        // ----- behaviour of the current state -----
        switch (State)
        {
            case EnemyState.Patrol:
                double target = waypoints[nextWaypoint];
                X += Math.Sign(target - X) * Math.Min(Speed * 0.5, Math.Abs(target - X));
                if (Math.Abs(X - target) < 0.01) nextWaypoint = 1 - nextWaypoint;   // turn around
                break;
            case EnemyState.Chase:
                X += Math.Sign(playerX - X) * Math.Min(Speed, distance);
                break;
            case EnemyState.Attack:
                log("    guard swings sword!");
                break;
            case EnemyState.Flee:
                X -= Math.Sign(playerX - X) * Speed * 1.5;
                break;
        }
    }
}

class Program
{
    static void Main()
    {
        var guard = new Guard { X = 0 };
        // the player's position each tick (walks in, fights, then the guard gets hurt)
        double[] playerPath = { 15, 14, 12, 10, 8, 7, 6, 6, 6, 6, 6, 9, 13, 18, 20, 20, 20, 20 };
        for (int tick = 0; tick < playerPath.Length; tick++)
        {
            if (tick == 15) guard.Health = 20;            // player lands a big hit
            Console.WriteLine($"tick {tick,2}: player {playerPath[tick],4:0.#} guard {guard.X,5:0.#} hp {guard.Health,3} state {guard.State}");
            guard.Update(playerPath[tick], Console.WriteLine);
        }
    }
}
