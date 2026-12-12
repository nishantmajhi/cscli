// Course: CSC214 Computer Graphics
// Unit 2.1: Scan Converting a Straight Line - Bresenham's Line Algorithm (all slopes)
// Uses only integer addition and comparison: the decision parameter
// p0 = 2dy - dx, then p += 2dy (if p < 0) or p += 2dy - 2dx. The general
// version swaps the roles of x and y for |m| > 1 and uses step signs for
// negative directions, so all eight octants work.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_bresenham_line.cpp -o cg_bresenham_line -lglut -lGLU -lGL && ./cg_bresenham_line [x1 y1 x2 y2]
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>

// ---------------------- Bresenham's algorithm (no OpenGL) ----------------------
struct Pixel { int x, y; };

std::vector<Pixel> bresenhamLine(int x1, int y1, int x2, int y2) {
    std::vector<Pixel> pixels;
    int dx = std::abs(x2 - x1), dy = std::abs(y2 - y1);
    int sx = (x2 >= x1) ? 1 : -1;             // step direction in x
    int sy = (y2 >= y1) ? 1 : -1;             // step direction in y
    int x = x1, y = y1;
    if (dx >= dy) {                           // |m| <= 1: x is the driving axis
        int p = 2 * dy - dx;
        for (int k = 0; k <= dx; k++) {
            pixels.push_back({x, y});
            x += sx;
            if (p < 0)
                p += 2 * dy;
            else {
                y += sy;
                p += 2 * dy - 2 * dx;
            }
        }
    } else {                                  // |m| > 1: y is the driving axis
        int p = 2 * dx - dy;
        for (int k = 0; k <= dy; k++) {
            pixels.push_back({x, y});
            y += sy;
            if (p < 0)
                p += 2 * dx;
            else {
                x += sx;
                p += 2 * dx - 2 * dy;
            }
        }
    }
    return pixels;
}
// ------------------------------ OpenGL display ------------------------------
int ux1 = 40, uy1 = 440, ux2 = 600, uy2 = 40;

void plot(const std::vector<Pixel> &px) {
    glBegin(GL_POINTS);
    for (const Pixel &p : px) glVertex2i(p.x, p.y);
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    for (int a = 0; a < 360; a += 15) {       // all slopes and directions
        double t = a * M_PI / 180;
        glColor3f(0.5f + 0.5f * cos(t), 0.5f + 0.5f * sin(t), 1);
        plot(bresenhamLine(320, 240, 320 + (int)(180 * cos(t)), 240 + (int)(180 * sin(t))));
    }
    glColor3f(1, 1, 0);
    plot(bresenhamLine(ux1, uy1, ux2, uy2));
    glFlush();
}

void printTable(int x1, int y1, int x2, int y2) {
    std::vector<Pixel> px = bresenhamLine(x1, y1, x2, y2);
    printf("Bresenham (%d,%d) -> (%d,%d):", x1, y1, x2, y2);
    for (const Pixel &p : px) printf(" (%d,%d)", p.x, p.y);
    printf("\n");
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    if (argc == 5) {
        ux1 = atoi(argv[1]); uy1 = atoi(argv[2]); ux2 = atoi(argv[3]); uy2 = atoi(argv[4]);
    }
    printTable(20, 10, 30, 18);   // textbook example, 0 < m < 1
    printTable(5, 5, 8, 12);      // m > 1
    printTable(10, 10, 4, 7);     // right to left
    printTable(0, 0, 6, -6);      // negative slope

    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Bresenham line drawing algorithm");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
