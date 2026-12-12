/* Course: CSC409 Advanced Java Programming
 * Unit 1: Packages, Path and ClassPath - using library packages, import, static import,
 * fully qualified names and access levels. (A real package needs a folder per package;
 * the layout and commands are shown in the comment at the bottom.)
 * Run: java aj_packages_access.java
 */
import java.time.LocalDate;            // single-type import
import java.util.*;                    // on-demand import of a whole package
import static java.lang.Math.sqrt;     // static import: use sqrt without "Math."
import static java.lang.Math.PI;

class aj_packages_access {
    public static void main(String[] args) {
        List<String> list = new ArrayList<>(List.of("java.lang", "java.util", "java.io", "java.sql"));
        Collections.sort(list);
        System.out.println("Some JDK packages: " + list);
        System.out.println("A java.time.LocalDate: " + LocalDate.of(2026, 1, 1) + ", today: " + LocalDate.now());
        java.util.Date d = new java.util.Date(0);   // fully qualified name, no import needed
        System.out.println("Epoch as java.util.Date: " + d.toInstant());
        System.out.println("sqrt(2) via static import = " + sqrt(2) + ", PI = " + PI);
        System.out.println("This class's package: '" + aj_packages_access.class.getPackageName() + "' (default package)");
        System.out.println("java.class.path = " + System.getProperty("java.class.path"));
        System.out.println("\nAccess levels: private (class) < default (package) < protected (package + subclasses) < public (everyone)");
    }
}
/*
 * Creating your own package:
 *
 *   project/
 *     edu/tu/csit/Calculator.java      ->  package edu.tu.csit;
 *                                          public class Calculator { public static int add(int a, int b) { return a + b; } }
 *     Main.java                        ->  import edu.tu.csit.Calculator;
 *                                          class Main { public static void main(String[] a) { System.out.println(Calculator.add(2, 3)); } }
 *
 *   javac -d out edu/tu/csit/Calculator.java Main.java   (-d creates out/edu/tu/csit/Calculator.class)
 *   java -cp out Main                                     (-cp / CLASSPATH tells the JVM where classes live)
 *
 * PATH must contain the JDK's bin folder so that the javac and java commands are found.
 */
