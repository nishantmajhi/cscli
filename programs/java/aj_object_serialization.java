/* Course: CSC409 Advanced Java Programming
 * Unit 1: Working with Files - reading and writing objects (serialization)
 * ObjectOutputStream/ObjectInputStream with a Serializable class, a transient field
 * (not saved) and serialVersionUID; saves and loads a list of objects.
 * Run: java aj_object_serialization.java   (works in the system temp directory)
 */
import java.io.*;
import java.util.ArrayList;
import java.util.List;

class aj_object_serialization {
    static class Student implements Serializable {
        private static final long serialVersionUID = 1L;
        private final int roll;
        private final String name;
        private transient String password;           // transient: skipped during serialization

        Student(int roll, String name, String password) { this.roll = roll; this.name = name; this.password = password; }

        @Override public String toString() { return "Student{roll=" + roll + ", name=" + name + ", password=" + password + "}"; }
    }

    public static void main(String[] args) throws IOException, ClassNotFoundException {
        File f = new File(System.getProperty("java.io.tmpdir"), "aj_students.ser");
        List<Student> list = new ArrayList<>();
        list.add(new Student(1, "Aarati", "secret1"));
        list.add(new Student(2, "Bishal", "secret2"));

        try (ObjectOutputStream out = new ObjectOutputStream(new FileOutputStream(f))) {
            out.writeObject(list);                     // the whole object graph is written
            out.writeInt(list.size());
        }
        System.out.println("Serialized " + list + "\n  to " + f.getName() + " (" + f.length() + " bytes)");

        try (ObjectInputStream in = new ObjectInputStream(new FileInputStream(f))) {
            @SuppressWarnings("unchecked")
            List<Student> back = (List<Student>) in.readObject();
            int n = in.readInt();
            System.out.println("Deserialized " + n + " objects:");
            for (Student s : back) System.out.println("  " + s + "   <- password is null (transient)");
        }
        f.delete();
    }
}
