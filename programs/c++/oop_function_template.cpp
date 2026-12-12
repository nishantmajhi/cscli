// Course: CSC166 Object Oriented Programming
// Unit 7: Function Templates
// One generic definition works for any type that supports the operations
// used: a generic swap, maximum, and bubble sort, plus an explicit
// specialization for C strings.
// Build: g++ -Wall -std=c++17 oop_function_template.cpp -o oop_function_template && ./oop_function_template
#include <cstring>
#include <iostream>
#include <string>
using namespace std;

template <typename T>
void swapValues(T &a, T &b) {
    T temp = a;
    a = b;
    b = temp;
}

template <typename T>
T maximum(T a, T b) { return (a > b) ? a : b; }

template <>                                  // explicit specialization
const char *maximum<const char *>(const char *a, const char *b) {
    return strcmp(a, b) > 0 ? a : b;         // compare contents, not addresses
}

template <typename T>
void bubbleSort(T arr[], int n) {
    for (int i = 0; i < n - 1; i++)
        for (int j = 0; j < n - 1 - i; j++)
            if (arr[j] > arr[j + 1]) swapValues(arr[j], arr[j + 1]);
}

template <typename T>
void printArray(const T arr[], int n) {
    for (int i = 0; i < n; i++) cout << arr[i] << " ";
    cout << endl;
}

int main() {
    int x = 3, y = 8;
    swapValues(x, y);                        // T deduced as int
    cout << "swapped ints   : x = " << x << ", y = " << y << endl;
    string s1 = "apple", s2 = "mango";
    swapValues(s1, s2);                      // T = string
    cout << "swapped strings: " << s1 << ", " << s2 << endl;

    cout << "maximum(4, 9)        = " << maximum(4, 9) << endl;
    cout << "maximum(2.5, 1.5)    = " << maximum(2.5, 1.5) << endl;
    cout << "maximum<double>(3, 2.9) = " << maximum<double>(3, 2.9) << "  (explicit type)" << endl;
    cout << "maximum(\"cat\", \"dog\") = " << maximum<const char *>("cat", "dog") << endl;

    int nums[] = {5, 2, 9, 1, 7};
    double reals[] = {3.3, 1.1, 2.2};
    char letters[] = {'d', 'a', 'c', 'b'};
    bubbleSort(nums, 5);
    bubbleSort(reals, 3);
    bubbleSort(letters, 4);
    cout << "sorted ints   : "; printArray(nums, 5);
    cout << "sorted doubles: "; printArray(reals, 3);
    cout << "sorted chars  : "; printArray(letters, 4);
    return 0;
}
