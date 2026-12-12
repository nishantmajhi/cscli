# Course: CSC325 Design and Analysis of Algorithms
# Unit 1.1: Foundation of Algorithm Analysis - detailed analysis of the factorial algorithm
# Iterative factorial: the loop body runs n - 1 times, so the algorithm makes
# n - 1 multiplications: T(n) = O(n) time and O(1) extra space. Python
# integers have no fixed size, so any n works.
# Run: python3 factorial.py      (reads n from standard input)
def factorial(n):
    product = 1
    for i in range(n, 1, -1):
        product *= i
    return product


def main():
    num = int(input("Enter a number: "))

    if num < 0:
        print("Factorial of negative number can't be calculated!")
        return

    print(f"Factorial of {num} = {factorial(num)}")


if __name__ == "__main__":
    main()
