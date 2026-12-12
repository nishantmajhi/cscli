/* Course: CSC409 Advanced Java Programming
 * Unit 1: Programming in Java - arrays, for-each loop, class and object, overloading,
 * access privileges, final and static modifiers.
 * Run: java aj_class_object_basics.java   (or: javac aj_class_object_basics.java && java aj_class_object_basics)
 * Note: file names are snake_case, so top-level classes are package-private (no "public").
 */
class aj_class_object_basics {
    // A simple class with private state, constructors and methods
    static class BankAccount {
        private static int accountsCreated = 0;      // static: shared by all objects
        public static final double MIN_BALANCE = 500; // final: a constant

        private final int number;                     // private: only this class can touch it
        private String owner;
        protected double balance;                     // protected: subclasses + same package

        BankAccount(String owner) { this(owner, MIN_BALANCE); }   // constructor overloading + this(...)
        BankAccount(String owner, double opening) {
            this.number = ++accountsCreated;
            this.owner = owner;
            this.balance = opening;
        }

        // method overloading: same name, different parameter lists
        void deposit(double amount) { balance += amount; }
        void deposit(double amount, String note) {
            deposit(amount);
            System.out.println("  note on account " + number + ": " + note);
        }

        String getOwner() { return owner; }           // getter / setter = encapsulation
        void setOwner(String owner) { this.owner = owner; }
        static int getAccountsCreated() { return accountsCreated; }

        @Override
        public String toString() { return "Account#" + number + "[" + owner + ", Rs. " + balance + "]"; }
    }

    static int sum(int... values) {                   // varargs overload
        int s = 0;
        for (int v : values) s += v;                  // for-each loop
        return s;
    }

    static double sum(double a, double b) { return a + b; }

    public static void main(String[] args) {
        // 1-D and 2-D arrays
        int[] marks = {78, 92, 65, 88};
        int total = 0;
        for (int m : marks) total += m;
        System.out.println("Marks total = " + total + ", average = " + (double) total / marks.length);

        int[][] matrix = {{1, 2, 3}, {4, 5, 6}};
        for (int[] row : matrix) {
            for (int x : row) System.out.print(x + " ");
            System.out.println();
        }
        String[] names = new String[3];               // default values are null
        System.out.println("Default String array element: " + names[0]);

        // Objects
        BankAccount a = new BankAccount("Ram");
        BankAccount b = new BankAccount("Sita", 10000);
        a.deposit(1500);
        b.deposit(2500, "salary");
        a.setOwner("Ram Bahadur");
        System.out.println(a);
        System.out.println(b);
        System.out.println("Accounts created (static) = " + BankAccount.getAccountsCreated());
        System.out.println("MIN_BALANCE (static final) = " + BankAccount.MIN_BALANCE);

        // Overloaded static methods
        System.out.println("sum(1,2,3) = " + sum(1, 2, 3) + ", sum(2.5, 3.5) = " + sum(2.5, 3.5));
    }
}
