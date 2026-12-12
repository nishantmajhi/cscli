// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - designing control schemes: tuning a platformer jump
// Designers specify a jump by height and time-to-apex; physics derives gravity
// and launch speed from them (g = 2h/t^2, v = 2h/t). The jump is simulated with
// semi-implicit Euler at Unity's 50 Hz FixedUpdate, compared with the exact
// arc, and "better jump" tweaks (faster fall, short hop on early release) are shown.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class JumpPhysics
{
    const double Dt = 0.02;                        // fixed physics step

    // returns (apex height, time in air)
    static (double apex, double airTime) Simulate(double v0, double gravity, double fallMultiplier,
                                                  double releaseTime, bool print)
    {
        double y = 0, vy = v0, t = 0, apex = 0;
        bool released = false;
        while (true)
        {
            if (!released && t >= releaseTime && vy > 0) { vy *= 0.5; released = true; }  // jump button let go: cut the rise
            double g = vy < 0 ? gravity * fallMultiplier : gravity;     // heavier when falling feels snappier
            vy -= g * Dt;                          // velocity first (semi-implicit Euler, stable)
            y += vy * Dt;                          // then position
            t += Dt;
            apex = Math.Max(apex, y);
            if (print && Math.Round(t / Dt) % 5 == 0 && y > 0)
                Console.WriteLine($"  t={t:F2}s  y={y:F3}  vy={vy,6:F2}  {new string(' ', (int)(y * 12))}o");
            if (y <= 0) return (apex, t);
        }
    }

    static void Main()
    {
        double height = 2.0;                       // designer: "jump 2 metres..."
        double timeToApex = 0.4;                   // "...reaching the top in 0.4 s"
        double gravity = 2 * height / (timeToApex * timeToApex);
        double v0 = 2 * height / timeToApex;
        Console.WriteLine($"Derived gravity {gravity:F2} m/s^2 (Earth 9.81), launch speed {v0:F2} m/s");

        Console.WriteLine("\nFull jump (button held):");
        var full = Simulate(v0, gravity, 1.0, double.MaxValue, true);
        Console.WriteLine($"  simulated apex {full.apex:F3} m (exact {height}), air time {full.airTime:F2} s (exact {2 * timeToApex})");
        Console.WriteLine("  (the small height gap is the integration error of a 20 ms step; smaller steps shrink it)");

        var fast = Simulate(v0, gravity, 2.0, double.MaxValue, false);
        Console.WriteLine($"\nFall multiplier 2x : apex {fast.apex:F3} m, air time {fast.airTime:F2} s (less floaty)");
        var hop = Simulate(v0, gravity, 2.0, 0.1, false);
        Console.WriteLine($"Released at 0.1 s  : apex {hop.apex:F3} m, air time {hop.airTime:F2} s (variable jump height)");

        Console.WriteLine("\nUnity: rb.velocity = new Vector2(rb.velocity.x, v0) on jump; Physics2D.gravity or rb.gravityScale for g.");
    }
}
