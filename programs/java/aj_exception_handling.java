/* Course: CSC409 Advanced Java Programming
 * Unit 1: Handling Exceptions - try, catch, finally, throw, throws, multi-catch,
 * try-with-resources and a user-defined (custom) exception class.
 * Run: java aj_exception_handling.java
 */
class aj_exception_handling {
    // Custom checked exception
    static class InsufficientBalanceException extends Exception {
        private static final long serialVersionUID = 1L;   // exceptions are Serializable
        private final double shortBy;
        InsufficientBalanceException(String msg, double shortBy) { super(msg); this.shortBy = shortBy; }
        double getShortBy() { return shortBy; }
    }

    static double balance = 1000;

    // "throws" declares that callers must handle the checked exception
    static void withdraw(double amount) throws InsufficientBalanceException {
        if (amount <= 0) throw new IllegalArgumentException("amount must be positive"); // unchecked
        if (amount > balance) throw new InsufficientBalanceException("Cannot withdraw " + amount, amount - balance);
        balance -= amount;
    }

    static class Resource implements AutoCloseable {
        Resource() { System.out.println("  resource opened"); }
        public void close() { System.out.println("  resource closed automatically"); }
    }

    public static void main(String[] args) {
        // 1. try / catch / finally
        try {
            int[] a = new int[3];
            a[5] = 10 / 2;
        } catch (ArrayIndexOutOfBoundsException e) {
            System.out.println("Caught: " + e);
        } finally {
            System.out.println("finally always runs");
        }

        // 2. multi-catch
        String[] inputs = {"42", "abc", null};
        for (String s : inputs) {
            try {
                System.out.println("Parsed " + Integer.parseInt(s.trim()));
            } catch (NumberFormatException | NullPointerException e) {
                System.out.println("Bad input '" + s + "': " + e.getClass().getSimpleName());
            }
        }

        // 3. custom exception with throw / throws
        try {
            withdraw(300);
            System.out.println("Withdrew 300, balance = " + balance);
            withdraw(5000);
        } catch (InsufficientBalanceException e) {
            System.out.println(e.getMessage() + " (short by " + e.getShortBy() + ")");
        }
        try {
            withdraw(-5);
        } catch (IllegalArgumentException | InsufficientBalanceException e) {
            System.out.println("Rejected: " + e.getMessage());
        }

        // 4. try-with-resources closes the resource even when an exception occurs
        try (Resource r = new Resource()) {
            System.out.println("  using " + r.getClass().getSimpleName() + " and dividing by zero...");
            System.out.println(1 / (args.length));     // args.length is 0 -> ArithmeticException
        } catch (ArithmeticException e) {
            System.out.println("Caught: " + e.getMessage());
        }
    }
}
