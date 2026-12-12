// Course: CSC378 NET Centric Computing
// Unit 1: Language Preliminaries - Delegate and Events
// The publisher/subscriber pattern with the standard EventHandler<TEventArgs>
// signature: a custom EventArgs class, raising events safely with ?.Invoke,
// subscribing and unsubscribing handlers (methods and lambdas).
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;

class TemperatureChangedEventArgs : EventArgs
{
    public double OldValue { get; }
    public double NewValue { get; }
    public TemperatureChangedEventArgs(double oldV, double newV) { OldValue = oldV; NewValue = newV; }
}

class Thermostat                                  // publisher
{
    private double temperature;
    public event EventHandler<TemperatureChangedEventArgs> TemperatureChanged;
    public event EventHandler Overheated;         // event with no extra data

    public double Temperature
    {
        get { return temperature; }
        set
        {
            if (value == temperature) return;
            double old = temperature;
            temperature = value;
            OnTemperatureChanged(new TemperatureChangedEventArgs(old, value));
            if (value > 40) Overheated?.Invoke(this, EventArgs.Empty);
        }
    }

    // protected virtual On<Event> method is the conventional way to raise
    protected virtual void OnTemperatureChanged(TemperatureChangedEventArgs e)
    {
        TemperatureChanged?.Invoke(this, e);      // null if nobody subscribed
    }
}

class Display                                     // subscriber
{
    public void Show(object sender, TemperatureChangedEventArgs e)
    {
        Console.WriteLine("  Display: {0} -> {1} C", e.OldValue, e.NewValue);
    }
}

class Events
{
    static void Main()
    {
        var t = new Thermostat();
        var d = new Display();

        t.TemperatureChanged += d.Show;
        t.TemperatureChanged += (s, e) =>
        {
            if (e.NewValue < e.OldValue) Console.WriteLine("  Logger : temperature dropped");
        };
        t.Overheated += (s, e) => Console.WriteLine("  ALARM  : overheated!");

        foreach (double v in new[] { 25.0, 30.0, 28.0, 45.0 })
        {
            Console.WriteLine("Set " + v);
            t.Temperature = v;
        }

        t.TemperatureChanged -= d.Show;           // unsubscribe
        Console.WriteLine("Set 20 (display unsubscribed)");
        t.Temperature = 20;
        // t.TemperatureChanged(null, null);      // error: only the publisher can raise an event
    }
}
