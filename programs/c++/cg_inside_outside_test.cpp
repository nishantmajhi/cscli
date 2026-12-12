// Course: CSC214 Computer Graphics
// Unit 2.3: Area Filling - Inside-Outside Tests (Odd-Even Rule and Nonzero Winding Number Rule)
// For a self-intersecting star polygon, every sample point is classified by
// both rules: odd-even counts ray crossings; nonzero winding sums +1/-1 for
// edges crossing the ray upward/downward. The centre of the star is
// outside by odd-even but inside by the winding rule.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_inside_outside_test.cpp -o cg_inside_outside_test -lglut -lGLU -lGL && ./cg_inside_outside_test
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <vector>

// ----------------------- Inside-outside tests (no OpenGL) -----------------------
struct Pt { double x, y; };

// Ray to the right from p: count edges that cross it
bool oddEvenInside(const std::vector<Pt> &poly, Pt p) {
    bool inside = false;
    for (size_t i = 0, j = poly.size() - 1; i < poly.size(); j = i++) {
        const Pt &a = poly[i], &b = poly[j];
        if ((a.y > p.y) != (b.y > p.y)) {
            double xCross = a.x + (p.y - a.y) * (b.x - a.x) / (b.y - a.y);
            if (xCross > p.x) inside = !inside;
        }
    }
    return inside;
}

// > 0 if b is left of line o->a
double cross(Pt o, Pt a, Pt b) { return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x); }

int windingNumber(const std::vector<Pt> &poly, Pt p) {
    int wn = 0;
    for (size_t i = 0; i < poly.size(); i++) {
        Pt a = poly[i], b = poly[(i + 1) % poly.size()];
        if (a.y <= p.y) {
            if (b.y > p.y && cross(a, b, p) > 0) wn++;      // upward crossing, p on the left
        } else {
            if (b.y <= p.y && cross(a, b, p) < 0) wn--;     // downward crossing, p on the right
        }
    }
    return wn;
}
// ------------------------------ OpenGL display ------------------------------
std::vector<Pt> star;

void drawPanel(double ox, bool useWinding) {
    glPointSize(3);
    glBegin(GL_POINTS);
    for (int y = 40; y < 440; y += 6)
        for (int x = 20; x < 300; x += 6) {
            Pt p = {x - 160.0, y - 240.0};
            bool in = useWinding ? windingNumber(star, p) != 0 : oddEvenInside(star, p);
            if (in) glColor3f(0.2f, 0.9f, 0.3f); else glColor3f(0.25f, 0.25f, 0.25f);
            glVertex2d(ox + x, y);
        }
    glEnd();
    glColor3f(1, 1, 1);
    glBegin(GL_LINE_LOOP);
    for (const Pt &p : star) glVertex2d(ox + 160 + p.x, 240 + p.y);
    glEnd();
    const char *t = useWinding ? "Nonzero winding rule" : "Odd-even rule";
    glRasterPos2d(ox + 90, 455);
    while (*t) glutBitmapCharacter(GLUT_BITMAP_HELVETICA_12, *t++);
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    drawPanel(0, false);
    drawPanel(320, true);
    glFlush();
}

int main(int argc, char **argv) {
    for (int k = 0; k < 5; k++) {                     // pentagram: visit every second vertex
        double a = M_PI / 2 + k * 4 * M_PI / 5;
        star.push_back({150 * cos(a), 150 * sin(a)});
    }
    Pt tests[] = {{0, 0}, {0, 120}, {200, 0}, {60, 60}};
    for (Pt p : tests)
        printf("Point (%5.1f, %5.1f): odd-even %-7s  winding number %d -> %s\n", p.x, p.y,
               oddEvenInside(star, p) ? "inside" : "outside", windingNumber(star, p),
               windingNumber(star, p) ? "inside" : "outside");

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Inside-outside tests");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
