// Course: CSC378 NET Centric Computing
// Unit 1: File IO - streams
// Byte-level streams: FileStream with Read/Write/Seek, BinaryWriter and
// BinaryReader for typed binary data, MemoryStream, and decorating a stream
// with GZipStream (compression) - all streams share the Stream base class.
// Build: dotnet new console -o Demo; copy this file over Demo/Program.cs; cd Demo; dotnet run   (.NET 6+)
using System;
using System.IO;
using System.IO.Compression;
using System.Text;

class Streams
{
    static void Main()
    {
        string path = Path.Combine(Path.GetTempPath(), "nc_streams_demo.bin");

        // FileStream: raw bytes
        byte[] data = Encoding.UTF8.GetBytes("Hello Stream");
        using (FileStream fs = new FileStream(path, FileMode.Create, FileAccess.ReadWrite))
        {
            fs.Write(data, 0, data.Length);
            Console.WriteLine("FileStream wrote {0} bytes, Position={1}", data.Length, fs.Position);
            fs.Seek(6, SeekOrigin.Begin);                  // random access
            byte[] buf = new byte[6];
            int n = fs.Read(buf, 0, buf.Length);
            Console.WriteLine("After Seek(6), read {0} bytes: {1}", n, Encoding.UTF8.GetString(buf));
        }

        // BinaryWriter/BinaryReader: typed values (must be read back in the same order)
        using (BinaryWriter bw = new BinaryWriter(File.Open(path, FileMode.Create)))
        {
            bw.Write(101);            // int  (4 bytes)
            bw.Write("Kiran");        // length-prefixed string
            bw.Write(3.85);           // double (8 bytes)
            bw.Write(true);
        }
        Console.WriteLine("\nBinary file size: " + new FileInfo(path).Length + " bytes");
        using (BinaryReader br = new BinaryReader(File.OpenRead(path)))
        {
            Console.WriteLine("Read back: id={0} name={1} gpa={2} active={3}",
                              br.ReadInt32(), br.ReadString(), br.ReadDouble(), br.ReadBoolean());
        }
        File.Delete(path);

        // MemoryStream: a stream backed by a byte array in memory
        using (MemoryStream ms = new MemoryStream())
        {
            StreamWriter sw = new StreamWriter(ms);
            sw.Write("in-memory text");
            sw.Flush();
            Console.WriteLine("\nMemoryStream length = " + ms.Length);
            ms.Position = 0;                               // rewind before reading
            Console.WriteLine("Read from MemoryStream: " + new StreamReader(ms).ReadToEnd());
        }

        // Stream decoration: GZipStream wraps another stream
        string text = new string('A', 1000) + new string('B', 1000);
        byte[] compressed;
        using (MemoryStream output = new MemoryStream())
        {
            using (GZipStream gz = new GZipStream(output, CompressionMode.Compress))
            {
                byte[] raw = Encoding.ASCII.GetBytes(text);
                gz.Write(raw, 0, raw.Length);
            }
            compressed = output.ToArray();
        }
        Console.WriteLine("\nGZip: {0} bytes -> {1} bytes", text.Length, compressed.Length);
        using (GZipStream gz = new GZipStream(new MemoryStream(compressed), CompressionMode.Decompress))
        using (StreamReader r = new StreamReader(gz))
        {
            Console.WriteLine("Decompressed equals original: " + (r.ReadToEnd() == text));
        }
    }
}
