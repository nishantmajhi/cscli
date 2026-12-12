// Course: CSC214 Computer Graphics
// Unit 3.4: Line Clipping - Liang-Barsky Algorithm
// Uses the parametric line x = x1 + u dx, y = y1 + u dy (0 <= u <= 1).
// For each window edge p_k = (-dx, dx, -dy, dy), q_k = (x1 - xmin,
// xmax - x1, y1 - ymin, ymax - y1); r = q/p updates u1 (entering, p < 0)
// or u2 (leaving, p > 0). The line is rejected if p = 0 and q < 0, or u1 > u2.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_liang_barsky_clipping.cpp -o cg_liang_barsky_clipping -lglut -lGLU -lGL && ./cg_liang_barsky_clipping
#include <GL/glut.h>
#include <cstdio>
#include <vector>

// ---------------------- Liang-Barsky algorithm (no OpenGL) ----------------------
double xmin = 160, ymin = 120, xmax = 480, ymax = 360;

bool liangBarsky(double &x1, double &y1, double &x2, double &y2, bool trace = false) {
    double dx = x2 - x1, dy = y2 - y1;
    double p[4] = {-dx, dx, -dy, dy};
    double q[4] = {x1 - xmin, xmax - x1, y1 - ymin, ymax - y1};
    double u1 = 0, u2 = 1;
    for (int k = 0; k < 4; k++) {
        if (p[k] == 0) {
            if (q[k] < 0) return false;        // parallel to this edge and outside it
        } else {
            double r = q[k] / p[k];
            if (p[k] < 0) { if (r > u1) u1 = r; }   // outside -> inside: entering
            else { if (r < u2) u2 = r; }            // inside -> outside: leaving
        }
        if (trace) printf("    k=%d p=%7.1f q=%7.1f  u1=%.3f u2=%.3f\n", k + 1, p[k], q[k], u1, u2);
    }
    if (u1 > u2) return false;
    x2 = x1 + u2 * dx;                         // compute x2 first: it uses the old x1
    y2 = y1 + u2 * dy;
    x1 = x1 + u1 * dx;
    y1 = y1 + u1 * dy;
    return true;
}
// ------------------------------ OpenGL display ------------------------------
struct Seg { double x1, y1, x2, y2; };
std::vector<Seg> lines = {{50, 50, 600, 420}, {200, 200, 400, 300}, {20, 400, 140, 460},
                          {100, 250, 560, 180}, {300, 20, 350, 470}, {500, 50, 620, 300},
                          {120, 100, 220, 60}, {420, 440, 620, 330}, {100, 300, 600, 300}};

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(1, 1, 0);
    glBegin(GL_LINE_LOOP);
    glVertex2d(xmin, ymin); glVertex2d(xmax, ymin); glVertex2d(xmax, ymax); glVertex2d(xmin, ymax);
    glEnd();
    glBegin(GL_LINES);
    for (Seg s : lines) {
        glColor3f(0.15f, 0.2f, 0.35f);
        glVertex2d(s.x1, s.y1); glVertex2d(s.x2, s.y2);
        if (liangBarsky(s.x1, s.y1, s.x2, s.y2)) {
            glColor3f(0.3f, 0.8f, 1);
            glVertex2d(s.x1, s.y1); glVertex2d(s.x2, s.y2);
        }
    }
    glEnd();
    glFlush();
}

int main(int argc, char **argv) {
    printf("Clip window (%.0f,%.0f)-(%.0f,%.0f)\n", xmin, ymin, xmax, ymax);
    for (int i = 0; i < 3; i++) {
        Seg s = lines[i];
        printf("Line (%.0f,%.0f)-(%.0f,%.0f):\n", s.x1, s.y1, s.x2, s.y2);
        if (liangBarsky(s.x1, s.y1, s.x2, s.y2, true))
            printf("  -> visible part (%.1f,%.1f)-(%.1f,%.1f)\n", s.x1, s.y1, s.x2, s.y2);
        else
            printf("  -> rejected\n");
    }
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Liang-Barsky line clipping");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
