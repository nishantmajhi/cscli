/* Course: CSC409 Advanced Java Programming
 * Unit 1.1: Programming in Java - Sample Java Program, Compiling and Running Java Programs
 * Iterative factorial: reads n with a Scanner, multiplies n x (n-1) x ... x 2
 * in a for loop and prints the result. A long holds results up to 20!.
 * The class is named factorial (lower case) to match the file name.
 * Build: javac factorial.java   Run: java factorial   (or just: java factorial.java)
 */
import java.util.Scanner;

public class factorial {
    static long factorial(int n) {
        long product = 1;
        for (int i = n; i > 1; i--) {
            product *= i;
        }
        return product;
    }

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        System.out.print("Enter a number: ");
        int num = scanner.nextInt();

        if (num < 0) {
            System.out.println("Factorial of negative number can't be calculated!");
            return;
        }

        System.out.println("Factorial of " + num + " = " + factorial(num));
    }
}
