// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - the game loop (input, update, render) with a fixed timestep
// Physics advances in fixed 1/50 s steps (like Unity's FixedUpdate) while
// rendering happens once per frame with a variable delta time (like Update);
// an accumulator decouples the two and interpolation smooths the drawn position.
// Frame times are simulated so the output is the same on every machine.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;

class FixedTimestepLoop
{
    const double FixedDt = 1.0 / 50.0;     // 20 ms physics step (Unity default)
    const double MaxFrameTime = 0.25;      // avoid the "spiral of death" after a long pause

    // simple physics state: a ball falling under gravity and bouncing on the floor
    struct State { public double Y, Vy; }

    static State Integrate(State s, double dt)
    {
        const double g = -9.81;
        s.Vy += g * dt;                    // semi-implicit Euler: velocity first,
        s.Y += s.Vy * dt;                  // then position with the new velocity
        if (s.Y < 0) { s.Y = 0; s.Vy = -s.Vy * 0.8; }   // bounce, losing 20% speed
        return s;
    }

    static void Main()
    {
        // pretend frame durations (seconds): a 60 fps game with a few slow frames
        double[] frameTimes = { 0.016, 0.017, 0.016, 0.050, 0.016, 0.033, 0.016, 0.300, 0.016, 0.017 };

        var current = new State { Y = 10, Vy = 0 };
        State previous = current;
        double accumulator = 0, time = 0;
        int physicsSteps = 0;

        Console.WriteLine("frame  dt(ms)  steps  sim time  rendered y (interpolated)");
        for (int frame = 0; frame < frameTimes.Length; frame++)
        {
            // 1. INPUT would be read here (keyboard, mouse, controller)
            double frameTime = Math.Min(frameTimes[frame], MaxFrameTime);
            accumulator += frameTime;

            // 2. UPDATE: run as many fixed steps as the elapsed time allows
            int steps = 0;
            while (accumulator >= FixedDt)
            {
                previous = current;
                current = Integrate(current, FixedDt);
                accumulator -= FixedDt;
                time += FixedDt;
                steps++; physicsSteps++;
            }

            // 3. RENDER: blend the last two physics states by the leftover fraction
            double alpha = accumulator / FixedDt;
            double renderY = current.Y * alpha + previous.Y * (1 - alpha);
            Console.WriteLine($"{frame,5}  {frameTimes[frame] * 1000,6:F0}  {steps,5}  {time,8:F2}  {renderY,8:F3}");
        }
        Console.WriteLine($"\n{physicsSteps} physics steps for {frameTimes.Length} frames.");
        Console.WriteLine("The 300 ms frame was clamped to 250 ms, so the simulation never tries to catch up forever.");
        Console.WriteLine("Variable-step alternative: position += velocity * deltaTime once per frame (Unity Update + Time.deltaTime).");
    }
}
