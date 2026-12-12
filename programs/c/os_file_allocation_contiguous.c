/* Course: CSC264 Operating Systems
 * Unit 5: File Management - Implementing files: contiguous allocation
 * Each file occupies a run of consecutive disk blocks; the directory stores
 * (start, length). Shows allocation, a failed request due to external
 * fragmentation, and random access block computation.
 * Build: gcc -Wall -Wextra -std=c11 os_file_allocation_contiguous.c -o os_file_allocation_contiguous
 * Run:   ./os_file_allocation_contiguous
 */
#include <stdio.h>
#include <string.h>

#define BLOCKS 32

static char disk[BLOCKS];               /* '.' free, otherwise file letter */
struct dir_entry { char name; int start, length; };
static struct dir_entry dir[10];
static int nfiles = 0;

static int create(char name, int length) {
    int run = 0;
    for (int b = 0; b < BLOCKS; b++) {
        run = disk[b] == '.' ? run + 1 : 0;
        if (run == length) {
            int start = b - length + 1;
            memset(disk + start, name, (size_t)length);
            dir[nfiles++] = (struct dir_entry){name, start, length};
            return start;
        }
    }
    return -1;
}

static void delete_file(char name) {
    for (int i = 0; i < nfiles; i++)
        if (dir[i].name == name) {
            memset(disk + dir[i].start, '.', (size_t)dir[i].length);
            dir[i] = dir[--nfiles];
            return;
        }
}

static void show(void) {
    printf("Disk: %.*s\n", BLOCKS, disk);
}

int main(void) {
    memset(disk, '.', BLOCKS);
    printf("A (6 blocks) at %d\n", create('A', 6));
    printf("B (4 blocks) at %d\n", create('B', 4));
    printf("C (8 blocks) at %d\n", create('C', 8));
    printf("D (5 blocks) at %d\n", create('D', 5));
    show();
    delete_file('B');
    printf("Deleted B\n");
    show();
    int free_total = 0;
    for (int b = 0; b < BLOCKS; b++) free_total += disk[b] == '.';
    printf("E (12 blocks) at %d  (free blocks = %d, but no run of 12: external fragmentation)\n",
           create('E', 12), free_total);

    printf("\nDirectory:\nFile  Start  Length\n");
    for (int i = 0; i < nfiles; i++)
        printf("%c     %5d  %6d\n", dir[i].name, dir[i].start, dir[i].length);
    for (int i = 0; i < nfiles; i++)
        if (dir[i].name == 'C')
            printf("\nRandom access: logical block 3 of C is disk block start+3 = %d\n",
                   dir[i].start + 3);
    return 0;
}
