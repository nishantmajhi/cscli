// Course: CSC378 NET Centric Computing
// Unit 2: .NET CLI - build, run, test and deploy .NET Core applications
// Unit tests run by "dotnet test": xUnit [Fact] and [Theory]/[InlineData]
// tests for a small GradeCalculator, including an expected exception.
// Build/run: dotnet new xunit -o GradeTests; copy this file over GradeTests/UnitTest1.cs;
//            cd GradeTests; dotnet test            (.NET 6+, needs the NuGet packages the template adds)
// Other CLI verbs: dotnet new sln; dotnet sln add ...; dotnet add reference ../App/App.csproj;
//   dotnet build -c Release; dotnet run; dotnet publish -c Release -o out; dotnet out/App.dll
using System;
using System.Collections.Generic;
using System.Linq;
using Xunit;

// ----- the code under test (normally in its own class library project) -----
public static class GradeCalculator
{
    public static string Grade(int marks)
    {
        if (marks < 0 || marks > 100)
            throw new ArgumentOutOfRangeException(nameof(marks), "marks must be 0..100");
        if (marks >= 80) return "Distinction";
        if (marks >= 60) return "First";
        if (marks >= 45) return "Second";
        if (marks >= 40) return "Pass";
        return "Fail";
    }

    public static double Average(IEnumerable<int> marks) =>
        marks.Any() ? marks.Average() : 0;
}

// ----- the tests -----
public class GradeCalculatorTests
{
    [Fact]                                           // one test case
    public void Average_OfEmptyList_IsZero()
    {
        Assert.Equal(0, GradeCalculator.Average(new List<int>()));
    }

    [Fact]
    public void Average_IsComputedCorrectly()
    {
        double avg = GradeCalculator.Average(new[] { 70, 80, 90 });
        Assert.Equal(80.0, avg, precision: 2);
    }

    [Theory]                                         // the same test with many inputs
    [InlineData(100, "Distinction")]
    [InlineData(80, "Distinction")]
    [InlineData(79, "First")]
    [InlineData(45, "Second")]
    [InlineData(40, "Pass")]
    [InlineData(0, "Fail")]
    public void Grade_UsesTheBoundaries(int marks, string expected)
    {
        Assert.Equal(expected, GradeCalculator.Grade(marks));
    }

    [Theory]
    [InlineData(-1)]
    [InlineData(101)]
    public void Grade_RejectsInvalidMarks(int marks)
    {
        var ex = Assert.Throws<ArgumentOutOfRangeException>(() => GradeCalculator.Grade(marks));
        Assert.Equal("marks", ex.ParamName);
    }
}
