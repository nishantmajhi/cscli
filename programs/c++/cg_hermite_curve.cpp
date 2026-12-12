// Course: CSC214 Computer Graphics
// Unit 5.2: Parametric Cubic Curves - Hermite Curves
// A Hermite segment is defined by end points P0, P1 and tangents R0, R1:
//   P(u) = (2u^3 - 3u^2 + 1)P0 + (-2u^3 + 3u^2)P1 + (u^3 - 2u^2 + u)R0 + (u^3 - u^2)R1
// Several segments share end points and tangents so the joined curve is C1
// continuous. Tangent vectors are drawn in green.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_hermite_curve.cpp -o cg_hermite_curve -lglut -lGLU -lGL && ./cg_hermite_curve
#include <GL/glut.h>
#include <cstdio>
#include <vector>

// -------------------------- Hermite curve (no OpenGL) --------------------------
struct Pt { double x, y; };

Pt hermite(Pt p0, Pt p1, Pt r0, Pt r1, double u) {
    double u2 = u * u, u3 = u2 * u;
    double h0 = 2 * u3 - 3 * u2 + 1, h1 = -2 * u3 + 3 * u2;      // Hermite blending functions
    double h2 = u3 - 2 * u2 + u, h3 = u3 - u2;
    return {h0 * p0.x + h1 * p1.x + h2 * r0.x + h3 * r1.x, h0 * p0.y + h1 * p1.y + h2 * r0.y + h3 * r1.y};
}
// ------------------------------ OpenGL display ------------------------------
std::vector<Pt> pts = {{60, 240}, {220, 400}, {400, 100}, {580, 300}};
std::vector<Pt> tan_ = {{300, 400}, {400, 0}, {300, 100}, {200, -400}};

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glLineWidth(2);
    glColor3f(1, 1, 0);
    glBegin(GL_LINE_STRIP);
    for (size_t i = 0; i + 1 < pts.size(); i++)
        for (int s = 0; s <= 50; s++) {
            Pt p = hermite(pts[i], pts[i + 1], tan_[i], tan_[i + 1], s / 50.0);
            glVertex2d(p.x, p.y);
        }
    glEnd();
    glLineWidth(1);
    glColor3f(0.2f, 1, 0.3f);                      // tangents drawn at 1/4 length
    glBegin(GL_LINES);
    for (size_t i = 0; i < pts.size(); i++) {
        glVertex2d(pts[i].x, pts[i].y);
        glVertex2d(pts[i].x + tan_[i].x / 4, pts[i].y + tan_[i].y / 4);
    }
    glEnd();
    glPointSize(8);
    glColor3f(1, 0.3f, 0.3f);
    glBegin(GL_POINTS);
    for (Pt p : pts) glVertex2d(p.x, p.y);
    glEnd();
    glFlush();
}

int main(int argc, char **argv) {
    printf("Hermite blending functions:\n   u     H0     H1     H2     H3\n");
    for (double u = 0; u <= 1.0001; u += 0.25)
        printf("%5.2f %6.3f %6.3f %6.3f %6.3f\n", u, 2 * u * u * u - 3 * u * u + 1, -2 * u * u * u + 3 * u * u,
               u * u * u - 2 * u * u + u, u * u * u - u * u);
    Pt mid = hermite(pts[0], pts[1], tan_[0], tan_[1], 0.5);
    printf("Midpoint of the first segment: (%.2f, %.2f)\n", mid.x, mid.y);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Hermite curve");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
