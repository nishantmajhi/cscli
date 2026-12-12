// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Arrays and String
// String immutability, common String methods, interpolation, verbatim strings,
// formatting, comparison, Split/Join, and StringBuilder for efficient building.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.Text;

class Strings
{
    static void Main()
    {
        string s = "  Tribhuvan University  ";
        string t = s.Trim();
        Console.WriteLine("Original      : [" + s + "]");
        Console.WriteLine("Trim          : [" + t + "]");
        Console.WriteLine("Length        : " + t.Length);
        Console.WriteLine("ToUpper       : " + t.ToUpper());
        Console.WriteLine("Substring(0,9): " + t.Substring(0, 9));
        Console.WriteLine("IndexOf(\"Uni\"): " + t.IndexOf("Uni"));
        Console.WriteLine("Replace       : " + t.Replace("University", "Univ."));
        Console.WriteLine("Contains(\"van\"): " + t.Contains("van"));
        Console.WriteLine("StartsWith(\"Tri\"): " + t.StartsWith("Tri"));
        Console.WriteLine("t[0]          : " + t[0]);

        // Strings are immutable: methods return NEW strings
        string orig = "abc";
        orig.ToUpper();
        Console.WriteLine("\nAfter orig.ToUpper() without assignment: " + orig);

        // Interpolation, composite formatting and verbatim strings
        string name = "Sita"; double gpa = 3.756;
        Console.WriteLine($"Interpolated : {name} has GPA {gpa:F2}");
        Console.WriteLine(string.Format("Composite    : {0,-6}|{1,8:F1}|", name, gpa));
        string path = @"C:\Users\sita\notes.txt";   // backslashes kept literally
        Console.WriteLine("Verbatim     : " + path);

        // Comparison
        Console.WriteLine("\n\"abc\" == \"ABC\"            : " + ("abc" == "ABC"));
        Console.WriteLine("Equals ignore case        : " +
                          string.Equals("abc", "ABC", StringComparison.OrdinalIgnoreCase));
        Console.WriteLine("Compare(\"apple\",\"mango\")  : " + string.Compare("apple", "mango"));

        // Split and Join
        string csv = "C,C++,Java,C#";
        string[] parts = csv.Split(',');
        Console.WriteLine("\nSplit gives " + parts.Length + " parts; Join with ' | ': " +
                          string.Join(" | ", parts));

        // Reverse a string and check palindrome
        char[] arr = "level".ToCharArray();
        Array.Reverse(arr);
        string rev = new string(arr);
        Console.WriteLine("Reverse of level = " + rev + ", palindrome: " + (rev == "level"));

        // StringBuilder: mutable buffer, avoids creating many temporary strings
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= 5; i++)
            sb.Append(i).Append(i < 5 ? "," : "");
        sb.Insert(0, "[").Append("]");
        Console.WriteLine("\nStringBuilder: " + sb.ToString() + " (capacity " + sb.Capacity + ")");
        Console.WriteLine("IsNullOrWhiteSpace(\"  \"): " + string.IsNullOrWhiteSpace("  "));
    }
}
