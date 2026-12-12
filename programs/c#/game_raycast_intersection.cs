// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - the maths behind Physics.Raycast
// A ray is origin + t * direction. Solving for t against a sphere (quadratic),
// a plane (one division) and an axis-aligned box (slab method) gives the hit
// distance and point; the closest hit among all objects is what a raycast reports.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;
using System.Numerics;

static class Raycast
{
    // sphere: |o + t d - c|^2 = r^2  ->  t^2 + 2(m.d)t + (m.m - r^2) = 0 with m = o - c, d normalized
    public static float? Sphere(Vector3 o, Vector3 d, Vector3 c, float r)
    {
        Vector3 m = o - c;
        float b = Vector3.Dot(m, d), cc = Vector3.Dot(m, m) - r * r;
        if (cc > 0 && b > 0) return null;                  // outside and pointing away
        float disc = b * b - cc;
        if (disc < 0) return null;                         // misses
        float t = -b - MathF.Sqrt(disc);
        return t < 0 ? 0 : t;                              // origin inside the sphere -> t = 0
    }

    // plane: n . (o + t d) = k
    public static float? Plane(Vector3 o, Vector3 d, Vector3 n, float k)
    {
        float denom = Vector3.Dot(n, d);
        if (MathF.Abs(denom) < 1e-6f) return null;         // parallel
        float t = (k - Vector3.Dot(n, o)) / denom;
        return t >= 0 ? t : null;
    }

    // box: intersect the three pairs of parallel planes ("slabs") and keep the overlap
    public static float? Box(Vector3 o, Vector3 d, Vector3 min, Vector3 max)
    {
        float tMin = 0, tMax = float.MaxValue;
        for (int axis = 0; axis < 3; axis++)
        {
            float oa = axis == 0 ? o.X : axis == 1 ? o.Y : o.Z;
            float da = axis == 0 ? d.X : axis == 1 ? d.Y : d.Z;
            float lo = axis == 0 ? min.X : axis == 1 ? min.Y : min.Z;
            float hi = axis == 0 ? max.X : axis == 1 ? max.Y : max.Z;
            if (MathF.Abs(da) < 1e-6f) { if (oa < lo || oa > hi) return null; continue; }
            float t1 = (lo - oa) / da, t2 = (hi - oa) / da;
            if (t1 > t2) (t1, t2) = (t2, t1);
            tMin = MathF.Max(tMin, t1); tMax = MathF.Min(tMax, t2);
            if (tMin > tMax) return null;
        }
        return tMin;
    }
}

class Program
{
    static void Main()
    {
        // a gun at eye height shooting along +Z, like Camera.main.transform.forward
        var origin = new Vector3(0, 1.5f, 0);
        var shots = new[] { new Vector3(0, 0, 1), new Vector3(0.3f, 0, 1), new Vector3(0, -0.3f, 1), new Vector3(-1, 0.2f, 0.2f) };

        foreach (var raw in shots)
        {
            Vector3 dir = Vector3.Normalize(raw);
            var hits = new List<(string name, float t)>();
            void Try(string name, float? t) { if (t is float v && v <= 100f) hits.Add((name, v)); }   // maxDistance 100

            Try("Enemy (sphere r=1 at z=10)", Raycast.Sphere(origin, dir, new Vector3(0, 1.5f, 10), 1));
            Try("Crate (box)", Raycast.Box(origin, dir, new Vector3(2, 0, 6), new Vector3(4, 2, 8)));
            Try("Ground (plane y=0)", Raycast.Plane(origin, dir, Vector3.UnitY, 0));
            Try("Wall (plane x=-5)", Raycast.Plane(origin, dir, Vector3.UnitX, -5));

            Console.Write($"dir ({dir.X:F2},{dir.Y:F2},{dir.Z:F2}): ");
            if (hits.Count == 0) { Console.WriteLine("no hit"); continue; }
            hits.Sort((a, b) => a.t.CompareTo(b.t));                // the closest collider wins
            var (name, t) = hits[0];
            Vector3 p = origin + dir * t;
            Console.WriteLine($"hit {name} at distance {t:F2}, point ({p.X:F2},{p.Y:F2},{p.Z:F2})" +
                              (hits.Count > 1 ? $"  [also behind it: {hits[1].name}]" : ""));
        }
    }
}
