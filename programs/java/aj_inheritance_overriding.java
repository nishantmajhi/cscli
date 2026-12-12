/* Course: CSC409 Advanced Java Programming
 * Unit 1: Programming in Java - inheritance, method overriding, super, abstract classes,
 * dynamic method dispatch (runtime polymorphism) and final methods/classes.
 * Run: java aj_inheritance_overriding.java
 */
class aj_inheritance_overriding {
    static abstract class Shape {
        protected final String name;
        Shape(String name) { this.name = name; }
        abstract double area();                       // must be overridden
        final String describe() {                     // final: cannot be overridden
            return String.format("%-10s area = %8.2f", name, area());
        }
    }

    static class Rectangle extends Shape {
        protected final double w, h;
        Rectangle(double w, double h) { this("Rectangle", w, h); }
        protected Rectangle(String name, double w, double h) { super(name); this.w = w; this.h = h; }
        @Override double area() { return w * h; }
    }

    static final class Square extends Rectangle {    // final class: no further subclasses
        Square(double side) { super("Square", side, side); }   // calls the parent constructor
        @Override public String toString() { return "Square(" + w + ") is-a Rectangle"; }
    }

    static class Circle extends Shape {
        private final double r;
        Circle(double r) { super("Circle"); this.r = r; }
        @Override double area() { return Math.PI * r * r; }
    }

    static class Employee {
        double salary() { return 30000; }
    }

    static class Manager extends Employee {
        @Override double salary() { return super.salary() + 20000; }   // reuse parent behaviour
    }

    public static void main(String[] args) {
        Shape[] shapes = {new Rectangle(4, 5), new Square(3), new Circle(2)};
        for (Shape s : shapes) System.out.println(s.describe());     // dynamic dispatch picks area()

        Shape s = shapes[1];
        System.out.println(s + "; instanceof Rectangle? " + (s instanceof Rectangle));
        if (s instanceof Square sq) System.out.println("Pattern-matched to Square, w = " + sq.w);

        Employee e = new Manager();                   // parent reference, child object
        System.out.println("Manager salary via Employee reference = " + e.salary());
    }
}
