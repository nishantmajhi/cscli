/* Course: CSC409 Advanced Java Programming
 * Unit 1: Working with Files - character stream classes
 * FileWriter/FileReader, BufferedWriter/BufferedReader (line by line), PrintWriter and
 * the File class (exists, length, list, delete). Counts lines, words and characters.
 * Run: java aj_character_stream_file.java   (works in the system temp directory)
 */
import java.io.*;

class aj_character_stream_file {
    public static void main(String[] args) throws IOException {
        File file = new File(System.getProperty("java.io.tmpdir"), "aj_students.txt");

        try (PrintWriter pw = new PrintWriter(new BufferedWriter(new FileWriter(file)))) {
            pw.println("101,Ram Sharma,3.4");
            pw.println("102,Sita Thapa,3.8");
            pw.printf("%d,%s,%.1f%n", 103, "Hari KC", 2.9);
        }
        try (FileWriter fw = new FileWriter(file, true)) {   // true = append mode
            fw.write("104,Gita Rai,3.1\n");
        }
        System.out.println("File: " + file.getName() + ", exists=" + file.exists() + ", size=" + file.length() + " chars");

        int lines = 0, words = 0, chars = 0;
        try (BufferedReader br = new BufferedReader(new FileReader(file))) {
            String line;
            while ((line = br.readLine()) != null) {          // null at end of file
                lines++;
                chars += line.length();
                String[] parts = line.split(",");
                words += parts[1].split(" ").length;
                System.out.printf("  roll %s  %-12s gpa %s%n", parts[0], parts[1], parts[2]);
            }
        }
        System.out.println("Lines = " + lines + ", name words = " + words + ", characters (no newlines) = " + chars);

        // Reading character by character with FileReader
        int vowels = 0;
        try (FileReader fr = new FileReader(file)) {
            int ch;
            while ((ch = fr.read()) != -1) if ("aeiouAEIOU".indexOf(ch) >= 0) vowels++;
        }
        System.out.println("Vowels in file = " + vowels);
        System.out.println("Deleted: " + file.delete());
    }
}
