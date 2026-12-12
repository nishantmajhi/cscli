/* Course: CSC409 Advanced Java Programming
 * Unit 1: Working with Files - RandomAccessFile
 * Stores fixed-length employee records and reads / updates the n-th record directly
 * with seek(), without reading the records before it.
 * Run: java aj_random_access_file.java   (works in the system temp directory)
 */
import java.io.File;
import java.io.IOException;
import java.io.RandomAccessFile;

class aj_random_access_file {
    static final int NAME_LEN = 20;                          // chars
    static final int RECORD_SIZE = 4 + NAME_LEN * 2 + 8;    // int + 20 chars + double = 52 bytes

    static void writeRecord(RandomAccessFile raf, int id, String name, double salary) throws IOException {
        raf.writeInt(id);
        StringBuilder sb = new StringBuilder(name);
        sb.setLength(NAME_LEN);                               // pad / cut to fixed length
        raf.writeChars(sb.toString());
        raf.writeDouble(salary);
    }

    static String readRecord(RandomAccessFile raf, int index) throws IOException {
        raf.seek((long) index * RECORD_SIZE);                // jump straight to the record
        int id = raf.readInt();
        char[] name = new char[NAME_LEN];
        for (int i = 0; i < NAME_LEN; i++) name[i] = raf.readChar();
        double salary = raf.readDouble();
        return String.format("#%d id=%d name=%-10s salary=%.1f", index, id, new String(name).trim(), salary);
    }

    public static void main(String[] args) throws IOException {
        File f = new File(System.getProperty("java.io.tmpdir"), "aj_employees.dat");
        try (RandomAccessFile raf = new RandomAccessFile(f, "rw")) {
            raf.setLength(0);
            writeRecord(raf, 1, "Anil", 45000);
            writeRecord(raf, 2, "Binita", 52000);
            writeRecord(raf, 3, "Chetan", 38000);
            writeRecord(raf, 4, "Deepa", 61000);
            System.out.println("File length = " + raf.length() + " bytes = " + raf.length() / RECORD_SIZE + " records");

            System.out.println("Read record 2 directly: " + readRecord(raf, 2));
            System.out.println("Read record 0 directly: " + readRecord(raf, 0));

            // update the salary of record 2 in place
            raf.seek(2L * RECORD_SIZE + 4 + NAME_LEN * 2);
            raf.writeDouble(40000);
            System.out.println("After raise          : " + readRecord(raf, 2));
            System.out.println("File pointer now at byte " + raf.getFilePointer());
        }
        f.delete();
    }
}
