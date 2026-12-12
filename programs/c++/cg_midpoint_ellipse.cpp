// Course: CSC214 Computer Graphics
// Unit 2.2: Scan Converting an Ellipse - Midpoint Ellipse Algorithm
// Region 1 (slope magnitude < 1) steps in x with
//   p1 = ry^2 - rx^2 ry + rx^2/4,
// region 2 steps in y with p2 evaluated at (x + 1/2, y - 1); the other three
// quadrants come from four-way symmetry.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_midpoint_ellipse.cpp -o cg_midpoint_ellipse -lglut -lGLU -lGL && ./cg_midpoint_ellipse [xc yc rx ry]
#include <GL/glut.h>
#include <cstdio>
#include <cstdlib>
#include <vector>

// --------------------- Midpoint ellipse algorithm (no OpenGL) ---------------------
struct Pixel { int x, y; };

void add4(std::vector<Pixel> &px, int xc, int yc, int x, int y) {
    px.push_back({xc + x, yc + y});
    px.push_back({xc - x, yc + y});
    px.push_back({xc + x, yc - y});
    px.push_back({xc - x, yc - y});
}

std::vector<Pixel> midpointEllipse(int xc, int yc, int rx, int ry, bool trace = false) {
    std::vector<Pixel> px;
    long rx2 = (long)rx * rx, ry2 = (long)ry * ry;
    long x = 0, y = ry;
    long dx = 2 * ry2 * x, dy = 2 * rx2 * y;

    // Region 1
    double p1 = ry2 - rx2 * ry + 0.25 * rx2;
    while (dx < dy) {
        if (trace) printf("  R1 (%ld,%ld) p1=%.2f\n", x, y, p1);
        add4(px, xc, yc, x, y);
        x++;
        dx += 2 * ry2;
        if (p1 < 0)
            p1 += dx + ry2;
        else {
            y--;
            dy -= 2 * rx2;
            p1 += dx - dy + ry2;
        }
    }
    // Region 2
    double p2 = ry2 * (x + 0.5) * (x + 0.5) + rx2 * (y - 1) * (y - 1) - rx2 * ry2;
    while (y >= 0) {
        if (trace) printf("  R2 (%ld,%ld) p2=%.2f\n", x, y, p2);
        add4(px, xc, yc, x, y);
        y--;
        dy -= 2 * rx2;
        if (p2 > 0)
            p2 += rx2 - dy;
        else {
            x++;
            dx += 2 * ry2;
            p2 += dx - dy + rx2;
        }
    }
    return px;
}
// ------------------------------ OpenGL display ------------------------------
int uxc = 320, uyc = 240, urx = 250, ury = 130;

void plot(const std::vector<Pixel> &px) {
    glBegin(GL_POINTS);
    for (const Pixel &p : px) glVertex2i(p.x, p.y);
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(1, 0.5f, 0);
    plot(midpointEllipse(uxc, uyc, urx, ury));
    glColor3f(0, 1, 0.5f);
    plot(midpointEllipse(uxc, uyc, ury, ury * 3 / 2 > 230 ? 230 : ury * 3 / 2));   // a tall one
    glFlush();
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    if (argc == 5) { uxc = atoi(argv[1]); uyc = atoi(argv[2]); urx = atoi(argv[3]); ury = atoi(argv[4]); }
    printf("Midpoint ellipse rx = 8, ry = 6 (first quadrant, textbook example):\n");
    midpointEllipse(0, 0, 8, 6, true);

    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Midpoint ellipse algorithm");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
