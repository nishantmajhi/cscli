// Course: CSC214 Computer Graphics
// Unit 3.4: Line Clipping - Cohen-Sutherland Algorithm
// Each end point gets a 4-bit region code (TBRL). If both codes are 0000 the
// line is trivially accepted; if their AND is non-zero it is trivially
// rejected; otherwise an outside end point is moved to the intersection
// with a window edge and the test repeats.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_cohen_sutherland_clipping.cpp -o cg_cohen_sutherland_clipping -lglut -lGLU -lGL && ./cg_cohen_sutherland_clipping
#include <GL/glut.h>
#include <cstdio>
#include <vector>

// -------------------- Cohen-Sutherland algorithm (no OpenGL) --------------------
const int INSIDE = 0, LEFT = 1, RIGHT = 2, BOTTOM = 4, TOP = 8;
double xmin = 160, ymin = 120, xmax = 480, ymax = 360;

int regionCode(double x, double y) {
    int code = INSIDE;
    if (x < xmin) code |= LEFT;
    else if (x > xmax) code |= RIGHT;
    if (y < ymin) code |= BOTTOM;
    else if (y > ymax) code |= TOP;
    return code;
}

// Clips the segment in place; returns false if it is completely outside
bool cohenSutherland(double &x1, double &y1, double &x2, double &y2, bool trace = false) {
    int c1 = regionCode(x1, y1), c2 = regionCode(x2, y2);
    while (true) {
        if (trace) printf("    codes %d%d%d%d and %d%d%d%d\n", c1 >> 3 & 1, c1 >> 2 & 1, c1 >> 1 & 1, c1 & 1,
                          c2 >> 3 & 1, c2 >> 2 & 1, c2 >> 1 & 1, c2 & 1);
        if (!(c1 | c2)) return true;            // both inside: accept
        if (c1 & c2) return false;              // both on the same outside side: reject
        int out = c1 ? c1 : c2;                 // pick an end point that is outside
        double x = 0, y = 0;
        if (out & TOP) { x = x1 + (x2 - x1) * (ymax - y1) / (y2 - y1); y = ymax; }
        else if (out & BOTTOM) { x = x1 + (x2 - x1) * (ymin - y1) / (y2 - y1); y = ymin; }
        else if (out & RIGHT) { y = y1 + (y2 - y1) * (xmax - x1) / (x2 - x1); x = xmax; }
        else { y = y1 + (y2 - y1) * (xmin - x1) / (x2 - x1); x = xmin; }
        if (out == c1) { x1 = x; y1 = y; c1 = regionCode(x1, y1); }
        else { x2 = x; y2 = y; c2 = regionCode(x2, y2); }
    }
}
// ------------------------------ OpenGL display ------------------------------
struct Seg { double x1, y1, x2, y2; };
std::vector<Seg> lines = {{50, 50, 600, 420}, {200, 200, 400, 300}, {20, 400, 140, 460},
                          {100, 250, 560, 180}, {300, 20, 350, 470}, {500, 50, 620, 300},
                          {120, 100, 220, 60}, {420, 440, 620, 330}};

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(1, 1, 0);
    glBegin(GL_LINE_LOOP);
    glVertex2d(xmin, ymin); glVertex2d(xmax, ymin); glVertex2d(xmax, ymax); glVertex2d(xmin, ymax);
    glEnd();
    glBegin(GL_LINES);
    for (Seg s : lines) {
        glColor3f(0.35f, 0.15f, 0.15f);        // original line, dim
        glVertex2d(s.x1, s.y1); glVertex2d(s.x2, s.y2);
        if (cohenSutherland(s.x1, s.y1, s.x2, s.y2)) {
            glColor3f(0.2f, 1, 0.3f);          // clipped part, bright
            glVertex2d(s.x1, s.y1); glVertex2d(s.x2, s.y2);
        }
    }
    glEnd();
    glFlush();
}

int main(int argc, char **argv) {
    printf("Clip window (%.0f,%.0f)-(%.0f,%.0f)\n", xmin, ymin, xmax, ymax);
    for (Seg s : lines) {
        printf("Line (%.0f,%.0f)-(%.0f,%.0f):\n", s.x1, s.y1, s.x2, s.y2);
        if (cohenSutherland(s.x1, s.y1, s.x2, s.y2, true))
            printf("  -> accepted as (%.1f,%.1f)-(%.1f,%.1f)\n", s.x1, s.y1, s.x2, s.y2);
        else
            printf("  -> rejected\n");
    }
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Cohen-Sutherland line clipping");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
