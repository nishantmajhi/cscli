// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - movement AI: seek, flee, arrive and wander steering
// Each behaviour returns a steering force = desired velocity - current velocity,
// clamped to a maximum, so characters turn and slow down smoothly instead of
// snapping. Prints the positions of a seeker, an arriver and a fleeing agent.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Numerics;

class Agent
{
    public string Name = "";
    public Vector2 Position, Velocity;
    public float MaxSpeed = 4f, MaxForce = 3f;

    static Vector2 Truncate(Vector2 v, float max) => v.Length() > max ? Vector2.Normalize(v) * max : v;

    public Vector2 Seek(Vector2 target) =>
        Truncate(Vector2.Normalize(target - Position) * MaxSpeed - Velocity, MaxForce);

    public Vector2 Flee(Vector2 threat) => -Seek(threat);

    // like seek, but the desired speed shrinks inside the slowing radius
    public Vector2 Arrive(Vector2 target, float slowingRadius = 3f)
    {
        Vector2 offset = target - Position;
        float distance = offset.Length();
        if (distance < 0.001f) return -Velocity;
        float speed = distance < slowingRadius ? MaxSpeed * distance / slowingRadius : MaxSpeed;
        return Truncate(offset / distance * speed - Velocity, MaxForce);
    }

    // random but smooth: seek a point on a circle in front that drifts a little each step
    float wanderAngle;
    public Vector2 Wander(Random rng)
    {
        wanderAngle += (float)(rng.NextDouble() - 0.5) * 0.8f;
        Vector2 heading = Velocity.LengthSquared() > 0 ? Vector2.Normalize(Velocity) : Vector2.UnitX;
        Vector2 circleCentre = Position + heading * 2f;
        return Seek(circleCentre + new Vector2(MathF.Cos(wanderAngle), MathF.Sin(wanderAngle)));
    }

    public void Apply(Vector2 force, float dt)
    {
        Velocity = Truncate(Velocity + force * dt, MaxSpeed);     // mass = 1
        Position += Velocity * dt;
    }
}

class Program
{
    static string P(Vector2 v) => $"({v.X,6:F2},{v.Y,6:F2})";

    static void Main()
    {
        var target = new Vector2(10, 5);
        var seeker = new Agent { Name = "seek", Position = new Vector2(0, 0) };
        var arriver = new Agent { Name = "arrive", Position = new Vector2(0, 0) };
        var prey = new Agent { Name = "flee", Position = new Vector2(8, 4), MaxSpeed = 3f };
        var wanderer = new Agent { Name = "wander", Position = new Vector2(0, 0), Velocity = new Vector2(1, 0) };
        var rng = new Random(7);
        const float dt = 0.1f;

        Console.WriteLine("  t      seek             arrive           flee (from seeker)  wander");
        for (int step = 0; step <= 60; step++)
        {
            if (step % 6 == 0)
                Console.WriteLine($"{step * dt,4:F1}  {P(seeker.Position)}  {P(arriver.Position)}  {P(prey.Position)}  {P(wanderer.Position)}");
            seeker.Apply(seeker.Seek(target), dt);
            arriver.Apply(arriver.Arrive(target), dt);
            prey.Apply(prey.Flee(seeker.Position), dt);
            wanderer.Apply(wanderer.Wander(rng), dt);
        }
        Console.WriteLine($"Distance to target: seek {Vector2.Distance(seeker.Position, target):F2} (overshoots and circles), " +
                          $"arrive {Vector2.Distance(arriver.Position, target):F2} (settles)");
    }
}
