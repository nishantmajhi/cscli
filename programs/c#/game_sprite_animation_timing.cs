// Course: CSC479 Game Technology
// Unit 2: Digital Prototyping - sprite sheet animation timing
// A sprite sheet is one texture cut into equal frames; an animation clip plays
// a range of frames at a fixed rate (e.g. 10 fps) independent of the game's
// frame rate by accumulating deltaTime. Shows looping and one-shot clips,
// UV rectangles for each frame, and switching clips (idle -> run -> jump).
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Collections.Generic;

class SpriteSheet
{
    public int Columns { get; }
    public int Rows { get; }
    public int FrameWidth { get; }
    public int FrameHeight { get; }
    public SpriteSheet(int textureW, int textureH, int cols, int rows)
    {
        Columns = cols; Rows = rows; FrameWidth = textureW / cols; FrameHeight = textureH / rows;
    }
    // pixel rectangle and normalized UVs (0..1) of frame index i, counted row by row
    public (int x, int y, float u, float v) Rect(int i)
    {
        int x = (i % Columns) * FrameWidth, y = (i / Columns) * FrameHeight;
        return (x, y, (float)x / (Columns * FrameWidth), (float)y / (Rows * FrameHeight));
    }
}

class Clip
{
    public string Name = ""; public int First; public int Count; public float Fps; public bool Loop;
}

class SpriteAnimator
{
    readonly Dictionary<string, Clip> clips = new();
    Clip current = null!;
    float timer;            // time spent on the current frame
    int frame;              // frame within the clip
    public bool Finished { get; private set; }

    public void Add(Clip c) => clips[c.Name] = c;

    public void Play(string name)
    {
        if (current != null && current.Name == name) return;   // do not restart the same clip
        current = clips[name]; timer = 0; frame = 0; Finished = false;
    }

    public void Update(float deltaTime)
    {
        if (Finished) return;
        timer += deltaTime;
        float frameDuration = 1f / current.Fps;
        while (timer >= frameDuration)                          // may skip frames on a slow frame
        {
            timer -= frameDuration;
            frame++;
            if (frame >= current.Count)
            {
                if (current.Loop) frame = 0;
                else { frame = current.Count - 1; Finished = true; break; }
            }
        }
    }

    public string ClipName => current.Name;
    public int SheetIndex => current.First + frame;
}

class Program
{
    static void Main()
    {
        var sheet = new SpriteSheet(512, 256, 8, 4);            // 8x4 frames of 64x64 pixels
        var anim = new SpriteAnimator();
        anim.Add(new Clip { Name = "idle", First = 0, Count = 4, Fps = 6, Loop = true });
        anim.Add(new Clip { Name = "run", First = 8, Count = 8, Fps = 12, Loop = true });
        anim.Add(new Clip { Name = "jump", First = 16, Count = 5, Fps = 10, Loop = false });

        anim.Play("idle");
        float dt = 1f / 30f;                                     // the game renders at 30 fps
        Console.WriteLine(" time  clip  sheet frame  pixel rect   uv");
        for (int f = 0; f <= 60; f++)
        {
            float t = f * dt;
            if (f == 15) anim.Play("run");                       // player starts moving
            if (f == 40) anim.Play("jump");                      // player jumps (plays once)
            if (anim.ClipName == "jump" && anim.Finished) anim.Play("idle");
            if (f % 5 == 0)
            {
                var r = sheet.Rect(anim.SheetIndex);
                Console.WriteLine($"{t,5:F2}  {anim.ClipName,-5} {anim.SheetIndex,6}     ({r.x,3},{r.y,3})  ({r.u:0.###},{r.v:0.###})");
            }
            anim.Update(dt);
        }
        Console.WriteLine("Unity equivalent: slice the sheet in the Sprite Editor, drag frames into an Animation clip, set Samples (fps).");
    }
}
