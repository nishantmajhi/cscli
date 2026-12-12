// Course: CSC214 Computer Graphics
// Unit 2.2: Scan Converting a Circle - Midpoint Circle Algorithm
// Computes the pixels of one octant (x from 0 while x < y) using the
// decision parameter p0 = 1 - r; p += 2x + 1 (inside) or p += 2x + 1 - 2y
// (outside), and plots the other seven octants by eight-way symmetry.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_midpoint_circle.cpp -o cg_midpoint_circle -lglut -lGLU -lGL && ./cg_midpoint_circle [xc yc r]
#include <GL/glut.h>
#include <cstdio>
#include <cstdlib>
#include <vector>

// --------------------- Midpoint circle algorithm (no OpenGL) ---------------------
struct Pixel { int x, y; };

void addSymmetric(std::vector<Pixel> &px, int xc, int yc, int x, int y) {
    Pixel pts[8] = {{xc + x, yc + y}, {xc - x, yc + y}, {xc + x, yc - y}, {xc - x, yc - y},
                    {xc + y, yc + x}, {xc - y, yc + x}, {xc + y, yc - x}, {xc - y, yc - x}};
    for (const Pixel &p : pts) px.push_back(p);
}

std::vector<Pixel> midpointCircle(int xc, int yc, int r, std::vector<Pixel> *octant = nullptr) {
    std::vector<Pixel> px;
    int x = 0, y = r;
    int p = 1 - r;                            // decision parameter at (1, r - 1/2)
    while (x <= y) {
        if (octant) octant->push_back({x, y});
        addSymmetric(px, xc, yc, x, y);
        x++;
        if (p < 0)
            p += 2 * x + 1;                   // midpoint inside: keep y
        else {
            y--;
            p += 2 * x + 1 - 2 * y;           // midpoint outside: decrement y
        }
    }
    return px;
}
// ------------------------------ OpenGL display ------------------------------
int uxc = 320, uyc = 240, ur = 150;

void plot(const std::vector<Pixel> &px) {
    glBegin(GL_POINTS);
    for (const Pixel &p : px) glVertex2i(p.x, p.y);
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(1, 1, 0);
    plot(midpointCircle(uxc, uyc, ur));
    glColor3f(0, 1, 1);                       // concentric circles
    for (int r = 20; r < ur; r += 30) plot(midpointCircle(uxc, uyc, r));
    glFlush();
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    if (argc == 4) { uxc = atoi(argv[1]); uyc = atoi(argv[2]); ur = atoi(argv[3]); }

    std::vector<Pixel> oct;
    midpointCircle(0, 0, 10, &oct);
    printf("First octant of a circle with r = 10 centred at the origin:\n");
    for (const Pixel &p : oct) printf(" (%d,%d)", p.x, p.y);
    printf("\n");

    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Midpoint circle algorithm");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
