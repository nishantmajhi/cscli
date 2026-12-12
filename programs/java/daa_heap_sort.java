/* Course: CSC325 Design and Analysis of Algorithms
 * Unit 3: Divide and Conquer - Heap sort (Heapify, Build-Heap, Heap-Sort)
 * Max-Heapify is O(log n), Build-Max-Heap is O(n), Heap sort is O(n log n), in place.
 * Prints timing for increasing n and for build-heap alone.
 * Run: java daa_heap_sort.java
 */
import java.util.Arrays;
import java.util.Random;

class daa_heap_sort {
    // Restore the max-heap property at node i, assuming its subtrees are heaps.
    static void maxHeapify(int[] a, int heapSize, int i) {
        int left = 2 * i + 1, right = 2 * i + 2, largest = i;
        if (left < heapSize && a[left] > a[largest]) largest = left;
        if (right < heapSize && a[right] > a[largest]) largest = right;
        if (largest != i) {
            int t = a[i]; a[i] = a[largest]; a[largest] = t;
            maxHeapify(a, heapSize, largest);
        }
    }

    static void buildMaxHeap(int[] a) {
        for (int i = a.length / 2 - 1; i >= 0; i--) maxHeapify(a, a.length, i); // leaves are heaps already
    }

    static void heapSort(int[] a) {
        buildMaxHeap(a);
        for (int end = a.length - 1; end > 0; end--) {
            int t = a[0]; a[0] = a[end]; a[end] = t;   // move current max to the end
            maxHeapify(a, end, 0);                      // heap shrinks by one
        }
    }

    public static void main(String[] args) {
        int[] demo = {4, 1, 3, 2, 16, 9, 10, 14, 8, 7};
        int[] heap = demo.clone();
        buildMaxHeap(heap);
        System.out.println("Input       : " + Arrays.toString(demo));
        System.out.println("Max-heap    : " + Arrays.toString(heap));
        heapSort(demo);
        System.out.println("Heap sorted : " + Arrays.toString(demo) + "\n");

        Random rnd = new Random(42);
        heapSort(rnd.ints(100000).toArray());
        System.out.printf("%10s %16s %14s %18s%n", "n", "build-heap (ms)", "heapsort (ms)", "ns / (n lg n)");
        for (int n = 1 << 14; n <= 1 << 22; n <<= 1) {
            int[] a = rnd.ints(n).toArray();
            int[] b = a.clone();
            long t0 = System.nanoTime(); buildMaxHeap(b); long t1 = System.nanoTime();
            long t2 = System.nanoTime(); heapSort(a); long t3 = System.nanoTime();
            System.out.printf("%10d %16.2f %14.2f %18.3f%n", n, (t1 - t0) / 1e6, (t3 - t2) / 1e6,
                    (t3 - t2) / (n * Math.log(n) / Math.log(2)));
        }
        System.out.println("Build-heap grows linearly; heap sort grows as n log n.");
    }
}
