/* Course: CSC264 Operating Systems
 * Unit 5: File Management - Directory operations and file attributes
 * Uses opendir()/readdir()/stat() to list a directory like "ls -li": inode
 * number, file type, permissions, link count, size and name.
 * Build: gcc -Wall -Wextra -std=c11 os_directory_listing.c -o os_directory_listing
 * Run:   ./os_directory_listing [directory]   (default: current directory)
 */
#define _DEFAULT_SOURCE
#include <dirent.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>

static char type_char(mode_t m) {
    if (S_ISDIR(m)) return 'd';
    if (S_ISLNK(m)) return 'l';
    if (S_ISFIFO(m)) return 'p';
    if (S_ISCHR(m)) return 'c';
    if (S_ISBLK(m)) return 'b';
    if (S_ISSOCK(m)) return 's';
    return '-';
}

int main(int argc, char *argv[]) {
    const char *path = argc > 1 ? argv[1] : ".";
    DIR *d = opendir(path);
    if (!d) {
        perror(path);
        return 1;
    }
    printf("%10s %-10s %5s %10s  %s\n", "inode", "mode", "links", "size", "name");
    struct dirent *e;
    while ((e = readdir(d)) != NULL) {
        char full[4096];
        snprintf(full, sizeof full, "%s/%s", path, e->d_name);
        struct stat st;
        if (lstat(full, &st) != 0) continue;
        char perm[11];
        perm[0] = type_char(st.st_mode);
        const char *rwx = "rwxrwxrwx";
        for (int i = 0; i < 9; i++)
            perm[i + 1] = (st.st_mode & (0400 >> i)) ? rwx[i] : '-';
        perm[10] = '\0';
        printf("%10lu %-10s %5lu %10ld  %s\n", (unsigned long)st.st_ino, perm,
               (unsigned long)st.st_nlink, (long)st.st_size, e->d_name);
    }
    closedir(d);
    return 0;
}
