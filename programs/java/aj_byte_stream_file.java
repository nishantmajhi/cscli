/* Course: CSC409 Advanced Java Programming
 * Unit 1: Working with Files - byte stream classes
 * FileOutputStream/FileInputStream, Buffered streams for copying a file, and
 * DataOutputStream/DataInputStream for writing primitive values in binary.
 * Run: java aj_byte_stream_file.java   (works in the system temp directory)
 */
import java.io.*;

class aj_byte_stream_file {
    public static void main(String[] args) throws IOException {
        File dir = new File(System.getProperty("java.io.tmpdir"));
        File src = new File(dir, "aj_bytes_src.bin"), dst = new File(dir, "aj_bytes_copy.bin");

        // 1. write raw bytes
        try (FileOutputStream out = new FileOutputStream(src)) {
            byte[] data = "Hello byte streams!\n".getBytes();
            out.write(data);
            for (int i = 0; i < 5; i++) out.write(65 + i);   // 'A'..'E' one byte at a time
        }
        System.out.println("Wrote " + src.length() + " bytes to " + src.getName());

        // 2. read them back one byte at a time
        try (FileInputStream in = new FileInputStream(src)) {
            int b;
            StringBuilder sb = new StringBuilder();
            while ((b = in.read()) != -1) sb.append((char) b);   // read() returns -1 at end of file
            System.out.print("Read back: " + sb);
            System.out.println();
        }

        // 3. copy with buffered streams and a byte array
        try (BufferedInputStream in = new BufferedInputStream(new FileInputStream(src));
             BufferedOutputStream out = new BufferedOutputStream(new FileOutputStream(dst))) {
            byte[] buffer = new byte[8];
            int n;
            while ((n = in.read(buffer)) > 0) out.write(buffer, 0, n);
        }
        System.out.println("Copied to " + dst.getName() + " (" + dst.length() + " bytes)");

        // 4. Data streams: binary int / double / boolean / UTF string
        File dataFile = new File(dir, "aj_data.bin");
        try (DataOutputStream out = new DataOutputStream(new FileOutputStream(dataFile))) {
            out.writeInt(101);
            out.writeUTF("Sita");
            out.writeDouble(3.75);
            out.writeBoolean(true);
        }
        try (DataInputStream in = new DataInputStream(new FileInputStream(dataFile))) {
            System.out.println("DataInputStream: roll=" + in.readInt() + " name=" + in.readUTF()
                    + " gpa=" + in.readDouble() + " active=" + in.readBoolean() + " (file size " + dataFile.length() + " bytes)");
        }
        for (File f : new File[] {src, dst, dataFile}) f.delete();
    }
}
