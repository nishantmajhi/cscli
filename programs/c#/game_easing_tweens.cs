// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - effective interface design: easing and tweening for "game feel"
// A tween moves a value from A to B over a duration; the easing function maps
// linear time t (0..1) to progress, giving UI panels, cameras and pickups a
// natural start/stop. Prints each curve as a small text chart.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;

static class Ease
{
    public static double Linear(double t) => t;
    public static double InQuad(double t) => t * t;                          // slow start
    public static double OutQuad(double t) => 1 - (1 - t) * (1 - t);          // slow end
    public static double InOutCubic(double t) => t < 0.5 ? 4 * t * t * t : 1 - Math.Pow(-2 * t + 2, 3) / 2;
    public static double OutBack(double t)                                     // overshoots then settles
    {
        const double c1 = 1.70158, c3 = c1 + 1;
        return 1 + c3 * Math.Pow(t - 1, 3) + c1 * Math.Pow(t - 1, 2);
    }
    public static double OutBounce(double t)
    {
        const double n = 7.5625, d = 2.75;
        if (t < 1 / d) return n * t * t;
        if (t < 2 / d) return n * (t -= 1.5 / d) * t + 0.75;
        if (t < 2.5 / d) return n * (t -= 2.25 / d) * t + 0.9375;
        return n * (t -= 2.625 / d) * t + 0.984375;
    }
}

class Tween
{
    readonly double from, to, duration; readonly Func<double, double> ease;
    double elapsed;
    public Tween(double from, double to, double duration, Func<double, double> ease)
    { this.from = from; this.to = to; this.duration = duration; this.ease = ease; }
    public bool Done => elapsed >= duration;
    public double Update(double dt)                    // call once per frame with Time.deltaTime
    {
        elapsed = Math.Min(elapsed + dt, duration);
        return from + (to - from) * ease(elapsed / duration);
    }
}

class Program
{
    static void Main()
    {
        var curves = new List<(string, Func<double, double>)>
        {
            ("Linear", Ease.Linear), ("InQuad", Ease.InQuad), ("OutQuad", Ease.OutQuad),
            ("InOutCubic", Ease.InOutCubic), ("OutBack", Ease.OutBack), ("OutBounce", Ease.OutBounce)
        };
        foreach (var (name, f) in curves)
        {
            Console.WriteLine(name);
            for (int i = 0; i <= 10; i += 2)
            {
                double t = i / 10.0, v = f(t);
                Console.WriteLine($"  t={t:F1} {v,6:F3} |{new string('=', (int)Math.Round(Math.Max(0, v) * 30))}");
            }
        }

        // tween a menu panel sliding in from x = -300 to x = 0 in 0.5 s at 60 fps
        var slide = new Tween(-300, 0, 0.5, Ease.OutBack);
        Console.Write("\nPanel x per frame (OutBack): ");
        while (!slide.Done) Console.Write($"{slide.Update(1 / 60.0):F0} ");
        Console.WriteLine("\nUnity: Mathf.Lerp(from, to, ease(t)) in Update, or a coroutine / DOTween / LeanTween.");
    }
}
