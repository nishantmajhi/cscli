// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - File IO
// The static File/Directory/Path helpers, writing and reading text files with
// StreamWriter/StreamReader, appending, reading line by line, parsing a CSV
// file, and FileInfo/DirectoryInfo for metadata. Works in a temp folder.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.IO;

class FileIO
{
    static void Main()
    {
        string dir = Path.Combine(Path.GetTempPath(), "nc_file_io_demo");
        Directory.CreateDirectory(dir);                    // no error if it already exists
        string file = Path.Combine(dir, "students.csv");
        Console.WriteLine("Working folder: " + dir);

        // 1. Write all text at once
        File.WriteAllText(file, "Roll,Name,Marks\n");

        // 2. Append with a StreamWriter (true = append mode)
        using (StreamWriter w = new StreamWriter(file, true))
        {
            w.WriteLine("1,Asha,78");
            w.WriteLine("2,Bimal,64");
            w.WriteLine("3,Chandra,91");
        }
        File.AppendAllLines(file, new[] { "4,Dipika,55" });

        // 3. Read line by line with a StreamReader and parse CSV
        Console.WriteLine("\nContents parsed with StreamReader:");
        int total = 0, count = 0;
        using (StreamReader r = new StreamReader(file))
        {
            r.ReadLine();                                  // skip header line
            string line;
            while ((line = r.ReadLine()) != null)
            {
                string[] f = line.Split(',');
                int marks = int.Parse(f[2]);
                total += marks; count++;
                Console.WriteLine("  Roll {0}: {1,-8} {2}", f[0], f[1], marks);
            }
        }
        Console.WriteLine("  Average marks = {0:F2}", (double)total / count);

        // 4. Read everything
        string[] lines = File.ReadAllLines(file);
        Console.WriteLine("\nFile.ReadAllLines -> " + lines.Length + " lines");

        // 5. Copy, move, metadata
        string backup = Path.Combine(dir, "students_backup.csv");
        File.Copy(file, backup, true);                     // overwrite = true
        FileInfo fi = new FileInfo(backup);
        Console.WriteLine("Backup: {0}, {1} bytes, extension {2}, exists {3}",
                          fi.Name, fi.Length, fi.Extension, fi.Exists);
        Console.WriteLine("Path.GetFileNameWithoutExtension: " + Path.GetFileNameWithoutExtension(file));

        Console.WriteLine("\nFiles in folder:");
        foreach (FileInfo f in new DirectoryInfo(dir).GetFiles("*.csv"))
            Console.WriteLine("  " + f.Name);

        // 6. Clean up
        Directory.Delete(dir, true);                       // recursive delete
        Console.WriteLine("\nFolder deleted: " + !Directory.Exists(dir));
    }
}
