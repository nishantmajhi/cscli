// Course: CSC378 NET Centric Computing
// Unit 3: HTTP and ASP.NET Core - HTTP, Request and Response Message Format
// Starts a tiny HTTP server with HttpListener on localhost, then sends it a
// hand-written raw HTTP request over a TCP socket and prints both the raw
// request and the raw response so the message format (start line, headers,
// blank line, body) is visible. Covers GET with query string and POST with a form body.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (uses port 18080)   (.NET 6+)
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Threading;

class HttpMessages
{
    const int Port = 18080;

    // Server side: what a web framework such as ASP.NET Core does for you.
    static void Serve(HttpListener listener, int requests)
    {
        for (int i = 0; i < requests; i++)
        {
            HttpListenerContext ctx = listener.GetContext();   // blocks until a request arrives
            HttpListenerRequest req = ctx.Request;
            string body = new StreamReader(req.InputStream).ReadToEnd();

            string reply;
            if (req.HttpMethod == "GET")
                reply = "Hello, " + (req.QueryString["name"] ?? "guest") + "!";
            else
                reply = "Received form data: " + body;

            byte[] bytes = Encoding.UTF8.GetBytes(reply);
            HttpListenerResponse res = ctx.Response;
            res.StatusCode = 200;                              // status line: HTTP/1.1 200 OK
            res.ContentType = "text/plain; charset=utf-8";
            res.Headers.Add("X-Demo", "NetCentric");
            res.ContentLength64 = bytes.Length;
            res.OutputStream.Write(bytes, 0, bytes.Length);
            res.Close();
        }
    }

    // Client side: write the request message by hand over TCP.
    static void SendRaw(string rawRequest)
    {
        Console.WriteLine("----- raw request -----");
        Console.Write(rawRequest.Replace("\r\n", "\n"));
        using (var client = new TcpClient("127.0.0.1", Port))
        using (NetworkStream ns = client.GetStream())
        {
            byte[] data = Encoding.ASCII.GetBytes(rawRequest);
            ns.Write(data, 0, data.Length);
            string response = new StreamReader(ns).ReadToEnd();
            Console.WriteLine("\n----- raw response -----");
            Console.WriteLine(response.Replace("\r\n", "\n"));
            Console.WriteLine();
        }
    }

    static void Main()
    {
        var listener = new HttpListener();
        listener.Prefixes.Add("http://127.0.0.1:" + Port + "/");
        listener.Start();
        var server = new Thread(() => Serve(listener, 2));
        server.Start();

        // Request = request line + headers + CRLF + optional body
        SendRaw("GET /hello?name=Sita HTTP/1.1\r\n" +
                "Host: 127.0.0.1:" + Port + "\r\n" +
                "Accept: text/plain\r\n" +
                "Connection: close\r\n" +
                "\r\n");

        string form = "user=ram&course=NCC";
        SendRaw("POST /submit HTTP/1.1\r\n" +
                "Host: 127.0.0.1:" + Port + "\r\n" +
                "Content-Type: application/x-www-form-urlencoded\r\n" +
                "Content-Length: " + form.Length + "\r\n" +
                "Connection: close\r\n" +
                "\r\n" + form);

        server.Join();
        listener.Stop();
        Console.WriteLine("Common methods: GET POST PUT DELETE PATCH HEAD OPTIONS");
        Console.WriteLine("Status classes: 1xx info, 2xx success, 3xx redirect, 4xx client error, 5xx server error");
    }
}
