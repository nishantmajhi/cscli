/* Course: CSC409 Advanced Java Programming
 * Unit 1: Programming in Java - collections framework and generics
 * ArrayList, LinkedList, HashSet, TreeSet, HashMap, TreeMap, Iterator, Comparator,
 * a generic class, a generic method and a bounded type parameter.
 * Run: java aj_collections_generics.java
 */
import java.util.*;

class aj_collections_generics {
    // Generic class: works for any type T
    static class Box<T> {
        private T value;
        void set(T value) { this.value = value; }
        T get() { return value; }
    }

    // Generic class with two type parameters
    record Pair<K, V>(K key, V value) {}

    // Generic method with a bounded type: T must be Comparable
    static <T extends Comparable<T>> T max(List<T> list) {
        T best = list.get(0);
        for (T x : list) if (x.compareTo(best) > 0) best = x;
        return best;
    }

    // Wildcard: accepts List<Integer>, List<Double>, ...
    static double total(List<? extends Number> nums) {
        double s = 0;
        for (Number n : nums) s += n.doubleValue();
        return s;
    }

    record Student(String name, int roll, double gpa) {}

    public static void main(String[] args) {
        List<String> list = new ArrayList<>(List.of("Java", "Python", "C", "Java"));
        list.add(1, "Kotlin");
        System.out.println("ArrayList   : " + list + ", get(2) = " + list.get(2));
        LinkedList<Integer> ll = new LinkedList<>(List.of(2, 3));
        ll.addFirst(1); ll.addLast(4);
        System.out.println("LinkedList  : " + ll);
        System.out.println("HashSet     : " + new HashSet<>(list) + " (no duplicates, no order)");
        System.out.println("TreeSet     : " + new TreeSet<>(list) + " (sorted)");

        Map<String, Integer> wordCount = new HashMap<>();
        for (String w : "to be or not to be".split(" ")) wordCount.merge(w, 1, Integer::sum);
        System.out.println("HashMap     : " + wordCount);
        System.out.println("TreeMap     : " + new TreeMap<>(wordCount));

        Iterator<String> it = list.iterator();         // safe removal while iterating
        while (it.hasNext()) if (it.next().equals("Java")) it.remove();
        System.out.println("After removing Java via Iterator: " + list);

        List<Student> students = new ArrayList<>(List.of(
                new Student("Asha", 3, 3.6), new Student("Bikash", 1, 3.9), new Student("Chandra", 2, 3.2)));
        students.sort(Comparator.comparingDouble(Student::gpa).reversed());
        System.out.println("Sorted by GPA desc: " + students.stream().map(Student::name).toList());
        Collections.sort(students, Comparator.comparingInt(Student::roll));
        System.out.println("Sorted by roll    : " + students.stream().map(Student::name).toList());

        Box<Integer> ib = new Box<>();
        ib.set(42);
        Box<String> sb = new Box<>();
        sb.set("generic");
        System.out.println("Box<Integer> = " + ib.get() + ", Box<String> = " + sb.get());
        System.out.println("Pair = " + new Pair<>("roll", 7));
        System.out.println("max(List<String>) = " + max(List.of("pear", "apple", "zebra", "mango")));
        System.out.println("total(List<Double>) = " + total(List.of(1.5, 2.5)) + ", total(List<Integer>) = " + total(List.of(1, 2, 3)));
    }
}
