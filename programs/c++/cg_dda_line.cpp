// Course: CSC214 Computer Graphics
// Unit 2.1: Scan Converting a Straight Line - DDA (Digital Differential Analyzer)
// Steps along the major axis in unit steps and adds the increment
// (dx/steps, dy/steps) to the other coordinate, rounding to the nearest
// pixel. Draws lines in all eight octants and prints the pixels of one line.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_dda_line.cpp -o cg_dda_line -lglut -lGLU -lGL && ./cg_dda_line [x1 y1 x2 y2]
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>

// ------------------------- DDA algorithm (no OpenGL) -------------------------
struct Pixel { int x, y; };

std::vector<Pixel> ddaLine(int x1, int y1, int x2, int y2) {
    std::vector<Pixel> pixels;
    int dx = x2 - x1, dy = y2 - y1;
    int steps = std::abs(dx) > std::abs(dy) ? std::abs(dx) : std::abs(dy);
    if (steps == 0) {                         // both end points are the same
        pixels.push_back({x1, y1});
        return pixels;
    }
    double xInc = dx / (double)steps;         // one of these is +1 or -1
    double yInc = dy / (double)steps;
    double x = x1, y = y1;
    for (int k = 0; k <= steps; k++) {
        pixels.push_back({(int)std::lround(x), (int)std::lround(y)});
        x += xInc;
        y += yInc;
    }
    return pixels;
}
// ------------------------------ OpenGL display ------------------------------
int ux1 = 50, uy1 = 60, ux2 = 590, uy2 = 420;   // user line (from the command line)

void plot(const std::vector<Pixel> &px) {
    glBegin(GL_POINTS);
    for (const Pixel &p : px) glVertex2i(p.x, p.y);
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(0.3f, 0.8f, 1);                 // a star of lines covering all octants
    for (int a = 0; a < 360; a += 20) {
        double t = a * M_PI / 180;
        plot(ddaLine(320, 240, 320 + (int)(150 * cos(t)), 240 + (int)(150 * sin(t))));
    }
    glColor3f(1, 1, 0);                       // the user's line
    plot(ddaLine(ux1, uy1, ux2, uy2));
    glFlush();
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    if (argc == 5) {
        ux1 = atoi(argv[1]); uy1 = atoi(argv[2]); ux2 = atoi(argv[3]); uy2 = atoi(argv[4]);
    }
    std::vector<Pixel> sample = ddaLine(2, 3, 12, 8);
    printf("DDA pixels for (2,3) -> (12,8):");
    for (const Pixel &p : sample) printf(" (%d,%d)", p.x, p.y);
    printf("\nDrawing user line (%d,%d) -> (%d,%d) in yellow\n", ux1, uy1, ux2, uy2);

    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("DDA line drawing algorithm");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
