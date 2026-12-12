// Course: CSC378 NET Centric Computing
// Unit 4: Dependency Injection and IoC containers (framework-free)
// Shows tight coupling vs constructor injection against an interface, then a
// minimal IoC container with Transient and Singleton lifetimes that resolves
// constructor dependencies automatically via reflection - a simplified model
// of ASP.NET Core's IServiceCollection/IServiceProvider.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
#nullable disable   // classic reference semantics: no nullable-reference warnings
using System;
using System.Collections.Generic;
using System.Linq;

interface IMessageSender { string Send(string to, string msg); }
class EmailSender : IMessageSender
{
    public string Send(string to, string msg) { return "Email to " + to + ": " + msg; }
}
class SmsSender : IMessageSender
{
    public string Send(string to, string msg) { return "SMS to " + to + ": " + msg; }
}

interface IClock { DateTime Now { get; } }
class SystemClock : IClock
{
    private static int created;
    public int Instance { get; } = ++created;
    public DateTime Now { get { return DateTime.Now; } }
}

// Tightly coupled: creates its own dependency, impossible to swap or test
class TightNotifier
{
    private readonly EmailSender sender = new EmailSender();
    public string Notify(string user) { return sender.Send(user, "Welcome"); }
}

// Loosely coupled: depends on abstractions received through the constructor
class Notifier
{
    private readonly IMessageSender sender;
    private readonly IClock clock;
    public Notifier(IMessageSender sender, IClock clock) { this.sender = sender; this.clock = clock; }
    public string Notify(string user)
    {
        return sender.Send(user, "Welcome (clock #" + ((SystemClock)clock).Instance + ")");
    }
}

enum Lifetime { Transient, Singleton }

class Container
{
    private readonly Dictionary<Type, Tuple<Type, Lifetime>> map = new Dictionary<Type, Tuple<Type, Lifetime>>();
    private readonly Dictionary<Type, object> singletons = new Dictionary<Type, object>();

    public Container AddTransient<TService, TImpl>() where TImpl : TService
    { map[typeof(TService)] = Tuple.Create(typeof(TImpl), Lifetime.Transient); return this; }

    public Container AddSingleton<TService, TImpl>() where TImpl : TService
    { map[typeof(TService)] = Tuple.Create(typeof(TImpl), Lifetime.Singleton); return this; }

    public T Resolve<T>() { return (T)Resolve(typeof(T)); }

    private object Resolve(Type service)
    {
        Tuple<Type, Lifetime> reg;
        Type impl = map.TryGetValue(service, out reg) ? reg.Item1 : service;
        if (reg != null && reg.Item2 == Lifetime.Singleton && singletons.ContainsKey(service))
            return singletons[service];

        // choose the constructor with most parameters and resolve each one recursively
        var ctor = impl.GetConstructors().OrderByDescending(c => c.GetParameters().Length).First();
        object[] args = ctor.GetParameters().Select(p => Resolve(p.ParameterType)).ToArray();
        object instance = ctor.Invoke(args);

        if (reg != null && reg.Item2 == Lifetime.Singleton) singletons[service] = instance;
        return instance;
    }
}

class DependencyInjection
{
    static void Main()
    {
        Console.WriteLine("Tight coupling : " + new TightNotifier().Notify("ram@example.com"));

        // manual (poor man's) injection
        var manual = new Notifier(new SmsSender(), new SystemClock());
        Console.WriteLine("Manual DI      : " + manual.Notify("9841000000"));

        // container: register once at startup, resolve anywhere
        var services = new Container()
            .AddTransient<IMessageSender, EmailSender>()
            .AddSingleton<IClock, SystemClock>();
        Notifier n1 = services.Resolve<Notifier>();
        Notifier n2 = services.Resolve<Notifier>();
        Console.WriteLine("Container n1   : " + n1.Notify("sita@example.com"));
        Console.WriteLine("Container n2   : " + n2.Notify("hari@example.com"));
        Console.WriteLine("Same Notifier (transient)?  " + ReferenceEquals(n1, n2));
        Console.WriteLine("Same IClock (singleton)?    " +
                          ReferenceEquals(services.Resolve<IClock>(), services.Resolve<IClock>()));

        // swapping implementation needs one line at registration, no change in Notifier
        services.AddTransient<IMessageSender, SmsSender>();
        Console.WriteLine("After swap     : " + services.Resolve<Notifier>().Notify("9800000000"));
    }
}
