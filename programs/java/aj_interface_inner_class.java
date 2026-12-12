/* Course: CSC409 Advanced Java Programming
 * Unit 1: Programming in Java - interfaces (default/static methods, multiple implementation),
 * inner classes: member inner, static nested, local and anonymous classes, and lambdas.
 * Run: java aj_interface_inner_class.java
 */
class aj_interface_inner_class {
    interface Payable {
        double TAX_RATE = 0.01;                       // interface fields are public static final
        double amount();
        default double tax() { return amount() * TAX_RATE; }   // default method
        static String currency() { return "NPR"; }   // static method
    }

    interface Printable { void print(); }

    // A class can implement many interfaces
    static class Invoice implements Payable, Printable {
        private final double total;
        Invoice(double total) { this.total = total; }
        public double amount() { return total; }
        public void print() { System.out.println("Invoice " + total + " " + Payable.currency() + ", tax " + tax()); }
    }

    // Outer class with a member (non-static) inner class
    private final String college = "Patan Multiple Campus";

    class Student {                                    // inner: has access to the outer object
        final String name;
        Student(String name) { this.name = name; }
        void show() { System.out.println(name + " studies at " + college); }
    }

    static class Counter {                             // static nested: no outer instance needed
        private int count;
        void increment() { count++; }
    }

    public static void main(String[] args) {
        new Invoice(25000).print();

        aj_interface_inner_class outer = new aj_interface_inner_class();
        aj_interface_inner_class.Student st = outer.new Student("Hari");   // needs an outer object
        st.show();

        Counter c = new Counter();
        c.increment(); c.increment();
        System.out.println("Static nested Counter = " + c.count);

        // Local class: declared inside a method
        class Greeter implements Printable {
            public void print() { System.out.println("Hello from a local class"); }
        }
        new Greeter().print();

        // Anonymous class: implement an interface on the spot
        Printable anon = new Printable() {
            @Override public void print() { System.out.println("Hello from an anonymous class"); }
        };
        anon.print();

        // Lambda: shorter form for a functional (single-method) interface
        Printable lambda = () -> System.out.println("Hello from a lambda");
        lambda.print();
        Payable fixed = () -> 1000;                    // amount() implemented by a lambda
        System.out.println("Lambda Payable tax = " + fixed.tax());
    }
}
