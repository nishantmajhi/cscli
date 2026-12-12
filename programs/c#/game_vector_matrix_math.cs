// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - the vector and matrix math behind Transform
// System.Numerics.Vector3/Matrix4x4 (same ideas as Unity's Vector3, Quaternion,
// Matrix4x4): length, normalize, dot (angles, facing, field of view), cross
// (normals, left/right), lerp, reflection, and translate-rotate-scale matrices.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Numerics;

class VectorMath
{
    static float R(float x) => MathF.Round(x, 3) + 0f;          // tidy tiny float errors like -4E-08
    static string F(Vector3 v) => $"({R(v.X):0.##}, {R(v.Y):0.##}, {R(v.Z):0.##})";
    static float Deg(float rad) => rad * 180f / MathF.PI;

    static void Main()
    {
        var player = new Vector3(0, 0, 0);
        var enemy = new Vector3(3, 0, 4);
        Vector3 toEnemy = enemy - player;                       // direction * distance

        Console.WriteLine($"toEnemy       = {F(toEnemy)}  length {toEnemy.Length()}  (Vector3.Distance {Vector3.Distance(player, enemy)})");
        Vector3 dir = Vector3.Normalize(toEnemy);               // unit vector: direction only
        Console.WriteLine($"normalized    = {F(dir)}  length {dir.Length():0.##}");
        Console.WriteLine($"move 2 units  = {F(player + dir * 2)}  (position += direction * speed * deltaTime)");

        // dot product: |a||b|cos(theta)
        var forward = new Vector3(0, 0, 1);                     // the player looks along +Z
        float dot = Vector3.Dot(forward, dir);
        Console.WriteLine($"\ndot(forward, dir) = {dot:0.###} -> angle {Deg(MathF.Acos(dot)):0.#} deg, " +
                          $"{(dot > 0 ? "in front" : "behind")}, inside 90-degree view cone: {dot >= MathF.Cos(MathF.PI / 4)}");

        // cross product: perpendicular vector; its sign tells left from right
        Vector3 cross = Vector3.Cross(forward, dir);
        Console.WriteLine($"cross(forward, dir) = {F(cross)} -> enemy is to the {(cross.Y > 0 ? "right" : "left")} (axes as in Unity: +X right, +Y up, +Z forward)");
        var a = new Vector3(1, 0, 0); var b = new Vector3(0, 0, 1);
        Console.WriteLine($"surface normal of the XZ plane = {F(Vector3.Normalize(Vector3.Cross(b, a)))}");

        // lerp and reflect
        Console.WriteLine($"\nLerp(player, enemy, 0.25) = {F(Vector3.Lerp(player, enemy, 0.25f))}  (smooth camera follow)");
        var ballVelocity = new Vector3(2, -3, 0);
        Console.WriteLine($"Reflect {F(ballVelocity)} off floor = {F(Vector3.Reflect(ballVelocity, Vector3.UnitY))}");

        // matrices: scale, then rotate, then translate (S * R * T with row vectors in System.Numerics)
        Matrix4x4 scale = Matrix4x4.CreateScale(2f);
        Matrix4x4 rotate = Matrix4x4.CreateRotationY(MathF.PI / 2);       // 90 degrees about Y
        Matrix4x4 translate = Matrix4x4.CreateTranslation(10, 0, 0);
        Matrix4x4 world = scale * rotate * translate;                       // local -> world (Transform)
        var localPoint = new Vector3(1, 0, 0);
        Console.WriteLine($"\nlocal {F(localPoint)} -> scaled {F(Vector3.Transform(localPoint, scale))} -> rotated " +
                          $"{F(Vector3.Transform(localPoint, scale * rotate))} -> world {F(Vector3.Transform(localPoint, world))}");
        Matrix4x4.Invert(world, out Matrix4x4 inverse);                    // world -> local (InverseTransformPoint)
        Console.WriteLine($"back to local with the inverse matrix: {F(Vector3.Transform(Vector3.Transform(localPoint, world), inverse))}");

        // quaternions avoid gimbal lock and interpolate smoothly (Unity: Quaternion.Slerp)
        Quaternion q0 = Quaternion.Identity;
        Quaternion q1 = Quaternion.CreateFromAxisAngle(Vector3.UnitY, MathF.PI);   // 180 degrees
        for (float t = 0; t <= 1.001f; t += 0.5f)
        {
            Quaternion q = Quaternion.Slerp(q0, q1, t);
            Console.WriteLine($"Slerp t={t:0.0}: forward becomes {F(Vector3.Transform(forward, q))}");
        }
    }
}
