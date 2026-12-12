// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - collision detection behind colliders
// What BoxCollider2D / CircleCollider2D do internally: AABB vs AABB, circle vs
// circle, circle vs AABB (closest point), point-in-box, and the minimum
// translation vector that pushes overlapping boxes apart (collision response).
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

readonly record struct Vec2(double X, double Y)
{
    public static Vec2 operator +(Vec2 a, Vec2 b) => new(a.X + b.X, a.Y + b.Y);
    public static Vec2 operator -(Vec2 a, Vec2 b) => new(a.X - b.X, a.Y - b.Y);
    public double LengthSquared => X * X + Y * Y;
    public override string ToString() => $"({X:0.##}, {Y:0.##})";
}

// axis-aligned bounding box stored as centre + half size
readonly record struct Aabb(Vec2 Center, Vec2 Half)
{
    public double MinX => Center.X - Half.X; public double MaxX => Center.X + Half.X;
    public double MinY => Center.Y - Half.Y; public double MaxY => Center.Y + Half.Y;
}

readonly record struct Circle(Vec2 Center, double Radius);

static class Collision
{
    // boxes overlap if they overlap on BOTH axes (separating axis theorem for AABBs)
    public static bool Overlaps(Aabb a, Aabb b) =>
        a.MinX <= b.MaxX && a.MaxX >= b.MinX && a.MinY <= b.MaxY && a.MaxY >= b.MinY;

    // compare squared distances: no square root needed
    public static bool Overlaps(Circle a, Circle b)
    {
        double r = a.Radius + b.Radius;
        return (a.Center - b.Center).LengthSquared <= r * r;
    }

    // clamp the circle centre onto the box to find the closest point
    public static bool Overlaps(Circle c, Aabb b)
    {
        var closest = new Vec2(Math.Clamp(c.Center.X, b.MinX, b.MaxX), Math.Clamp(c.Center.Y, b.MinY, b.MaxY));
        return (c.Center - closest).LengthSquared <= c.Radius * c.Radius;
    }

    public static bool Contains(Aabb b, Vec2 p) => p.X >= b.MinX && p.X <= b.MaxX && p.Y >= b.MinY && p.Y <= b.MaxY;

    // smallest push that separates a from b (move along the axis of least overlap)
    public static Vec2 MinimumTranslation(Aabb a, Aabb b)
    {
        double overlapX = Math.Min(a.MaxX, b.MaxX) - Math.Max(a.MinX, b.MinX);
        double overlapY = Math.Min(a.MaxY, b.MaxY) - Math.Max(a.MinY, b.MinY);
        if (overlapX <= 0 || overlapY <= 0) return new Vec2(0, 0);
        if (overlapX < overlapY)
            return new Vec2(a.Center.X < b.Center.X ? -overlapX : overlapX, 0);
        return new Vec2(0, a.Center.Y < b.Center.Y ? -overlapY : overlapY);
    }
}

class Program
{
    static void Main()
    {
        var player = new Aabb(new Vec2(0, 0), new Vec2(1, 1));      // 2x2 box at the origin
        var wall = new Aabb(new Vec2(1.5, 0.2), new Vec2(1, 2));
        var coin = new Circle(new Vec2(5, 0), 0.5);
        var enemy = new Circle(new Vec2(2.2, 2.2), 0.6);
        var bullet = new Circle(new Vec2(4.6, 0.3), 0.2);

        Console.WriteLine($"player box  {player.Center} half {player.Half}");
        Console.WriteLine($"AABB player vs wall     : {Collision.Overlaps(player, wall)}");
        Console.WriteLine($"Circle bullet vs coin   : {Collision.Overlaps(bullet, coin)}");
        Console.WriteLine($"Circle enemy vs player  : {Collision.Overlaps(enemy, player)} (corner gap)");
        Console.WriteLine($"Point (0.5,0.5) in box  : {Collision.Contains(player, new Vec2(0.5, 0.5))}");

        // collision response: push the player out of the wall
        Vec2 mtv = Collision.MinimumTranslation(player, wall);
        var resolved = player with { Center = player.Center + mtv };
        Console.WriteLine($"MTV {mtv} -> player moved to {resolved.Center}, still overlapping: " +
                          $"{Collision.MinimumTranslation(resolved, wall).LengthSquared > 0}");

        // a moving circle checked each frame (discrete detection can tunnel through thin walls!)
        var ball = new Circle(new Vec2(-6, 0), 0.5);
        var velocity = new Vec2(2, 0);
        for (int frame = 1; frame <= 5; frame++)
        {
            ball = ball with { Center = ball.Center + velocity };
            Console.WriteLine($"frame {frame}: ball at {ball.Center} hits player: {Collision.Overlaps(ball, player)}");
        }
    }
}
