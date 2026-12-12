// Course: CSC214 Computer Graphics
// Unit 5.2: Representing Curves - Bezier Curves
// Evaluates a Bezier curve of any degree from its control points in two
// ways: with Bernstein blending functions B(k,n)(u) = C(n,k) u^k (1-u)^(n-k),
// and with de Casteljau's repeated linear interpolation (drawn as the
// construction lines at u = t). Drag control points with the left mouse
// button; keys a/z animate t.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_bezier_curve.cpp -o cg_bezier_curve -lglut -lGLU -lGL && ./cg_bezier_curve
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <vector>

// --------------------------- Bezier curve (no OpenGL) ---------------------------
struct Pt { double x, y; };

double binomial(int n, int k) {
    double r = 1;
    for (int i = 1; i <= k; i++) r = r * (n - k + i) / i;
    return r;
}

Pt bezierBernstein(const std::vector<Pt> &cp, double u) {
    int n = cp.size() - 1;
    Pt p = {0, 0};
    for (int k = 0; k <= n; k++) {
        double b = binomial(n, k) * pow(u, k) * pow(1 - u, n - k);   // blending function
        p.x += cp[k].x * b;
        p.y += cp[k].y * b;
    }
    return p;
}

// de Casteljau: returns all intermediate levels (last level = the curve point)
std::vector<std::vector<Pt>> deCasteljau(const std::vector<Pt> &cp, double u) {
    std::vector<std::vector<Pt>> levels = {cp};
    while (levels.back().size() > 1) {
        const std::vector<Pt> &prev = levels.back();
        std::vector<Pt> next;
        for (size_t i = 0; i + 1 < prev.size(); i++)
            next.push_back({(1 - u) * prev[i].x + u * prev[i + 1].x, (1 - u) * prev[i].y + u * prev[i + 1].y});
        levels.push_back(next);
    }
    return levels;
}
// ------------------------------ OpenGL display ------------------------------
std::vector<Pt> ctrl = {{60, 80}, {150, 400}, {330, 430}, {420, 90}, {580, 300}};
double tShow = 0.4;
int dragging = -1;

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    auto levels = deCasteljau(ctrl, tShow);
    for (size_t L = 0; L < levels.size(); L++) {         // control polygon + construction
        glColor3f(0.3f + 0.15f * L, 0.3f, 0.6f - 0.1f * L);
        glBegin(GL_LINE_STRIP);
        for (Pt p : levels[L]) glVertex2d(p.x, p.y);
        glEnd();
    }
    glLineWidth(2);
    glColor3f(1, 1, 0);
    glBegin(GL_LINE_STRIP);
    for (int i = 0; i <= 200; i++) { Pt p = bezierBernstein(ctrl, i / 200.0); glVertex2d(p.x, p.y); }
    glEnd();
    glLineWidth(1);
    glPointSize(8);
    glBegin(GL_POINTS);
    glColor3f(1, 0.3f, 0.3f);
    for (Pt p : ctrl) glVertex2d(p.x, p.y);
    glColor3f(0.3f, 1, 0.3f);
    glVertex2d(levels.back()[0].x, levels.back()[0].y);
    glEnd();
    glutSwapBuffers();
}

void mouse(int b, int s, int x, int y) {
    y = 480 - y;
    if (b == GLUT_LEFT_BUTTON && s == GLUT_DOWN) {
        for (size_t i = 0; i < ctrl.size(); i++)
            if (fabs(ctrl[i].x - x) < 10 && fabs(ctrl[i].y - y) < 10) dragging = i;
    } else dragging = -1;
}
void motion(int x, int y) {
    if (dragging >= 0) { ctrl[dragging] = {(double)x, (double)(480 - y)}; glutPostRedisplay(); }
}
void keyboard(unsigned char k, int, int) {
    if (k == 'a' && tShow < 1) tShow += 0.05;
    if (k == 'z' && tShow > 0) tShow -= 0.05;
    glutPostRedisplay();
}

int main(int argc, char **argv) {
    printf("Degree-%zu Bezier curve. Bernstein vs de Casteljau:\n", ctrl.size() - 1);
    for (double u = 0; u <= 1.0001; u += 0.25) {
        Pt a = bezierBernstein(ctrl, u), b = deCasteljau(ctrl, u).back()[0];
        printf("  u = %.2f: (%.2f, %.2f)  (%.2f, %.2f)\n", u, a.x, a.y, b.x, b.y);
    }
    printf("Drag the red control points; a/z change t for the construction.\n");

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Bezier curve");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMouseFunc(mouse);
    glutMotionFunc(motion);
    glutKeyboardFunc(keyboard);
    glutMainLoop();
    return 0;
}
