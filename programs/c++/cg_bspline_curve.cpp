// Course: CSC214 Computer Graphics
// Unit 5.2: Representing Curves - B-Spline Curves
// A uniform cubic B-spline: each segment uses four consecutive control
// points and the blending functions (1/6)[(1-u)^3, 3u^3-6u^2+4,
// -3u^3+3u^2+3u+1, u^3]. Unlike a Bezier curve, moving one control point
// changes the curve only locally. A general Cox-de Boor version with an
// open (clamped) knot vector is also drawn.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_bspline_curve.cpp -o cg_bspline_curve -lglut -lGLU -lGL && ./cg_bspline_curve
#include <GL/glut.h>
#include <cstdio>
#include <vector>

// -------------------------- B-spline curves (no OpenGL) --------------------------
struct Pt { double x, y; };

// Uniform cubic B-spline segment between control points i..i+3
Pt uniformCubic(const std::vector<Pt> &c, int i, double u) {
    double b0 = (1 - u) * (1 - u) * (1 - u) / 6;
    double b1 = (3 * u * u * u - 6 * u * u + 4) / 6;
    double b2 = (-3 * u * u * u + 3 * u * u + 3 * u + 1) / 6;
    double b3 = u * u * u / 6;
    return {b0 * c[i].x + b1 * c[i + 1].x + b2 * c[i + 2].x + b3 * c[i + 3].x,
            b0 * c[i].y + b1 * c[i + 1].y + b2 * c[i + 2].y + b3 * c[i + 3].y};
}

// Cox-de Boor recursion for the basis function N(k, d)(u)
double basis(int k, int d, double u, const std::vector<double> &t) {
    if (d == 1) return (t[k] <= u && u < t[k + 1]) ? 1 : 0;
    double a = 0, b = 0;
    if (t[k + d - 1] != t[k]) a = (u - t[k]) / (t[k + d - 1] - t[k]) * basis(k, d - 1, u, t);
    if (t[k + d] != t[k + 1]) b = (t[k + d] - u) / (t[k + d] - t[k + 1]) * basis(k + 1, d - 1, u, t);
    return a + b;
}

// Open uniform knot vector for n+1 control points and order d (degree d-1)
std::vector<double> openKnots(int n, int d) {
    std::vector<double> t;
    for (int j = 0; j <= n + d; j++) t.push_back(j < d ? 0 : (j <= n ? j - d + 1 : n - d + 2));
    return t;
}

Pt bspline(const std::vector<Pt> &c, int d, double u, const std::vector<double> &t) {
    Pt p = {0, 0};
    for (size_t k = 0; k < c.size(); k++) {
        double N = basis(k, d, u, t);
        p.x += N * c[k].x;
        p.y += N * c[k].y;
    }
    return p;
}
// ------------------------------ OpenGL display ------------------------------
std::vector<Pt> ctrl = {{40, 100}, {100, 380}, {200, 420}, {260, 150}, {360, 80}, {420, 380}, {520, 420}, {600, 120}};

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(0.4f, 0.4f, 0.6f);
    glBegin(GL_LINE_STRIP);
    for (Pt p : ctrl) glVertex2d(p.x, p.y);
    glEnd();

    glLineWidth(2);
    glColor3f(0.2f, 1, 0.4f);                        // uniform cubic: does not reach the ends
    glBegin(GL_LINE_STRIP);
    for (size_t i = 0; i + 3 < ctrl.size(); i++)
        for (int s = 0; s <= 30; s++) { Pt p = uniformCubic(ctrl, i, s / 30.0); glVertex2d(p.x, p.y); }
    glEnd();

    int d = 4;                                       // order 4 = cubic, clamped ends
    std::vector<double> t = openKnots(ctrl.size() - 1, d);
    double uMax = t.back();
    glColor3f(1, 0.7f, 0.2f);
    glBegin(GL_LINE_STRIP);
    for (int s = 0; s < 300; s++) { Pt p = bspline(ctrl, d, uMax * s / 300.0, t); glVertex2d(p.x, p.y); }
    glVertex2d(ctrl.back().x, ctrl.back().y);        // u = uMax is the last control point
    glEnd();
    glLineWidth(1);

    glPointSize(7);
    glColor3f(1, 0.3f, 0.3f);
    glBegin(GL_POINTS);
    for (Pt p : ctrl) glVertex2d(p.x, p.y);
    glEnd();
    glFlush();
}

int main(int argc, char **argv) {
    std::vector<double> t = openKnots(ctrl.size() - 1, 4);
    printf("Open knot vector for %zu control points, order 4:", ctrl.size());
    for (double k : t) printf(" %.0f", k);
    printf("\nPartition of unity check at u = 2.5: sum of N(k,4) = ");
    double sum = 0;
    for (size_t k = 0; k < ctrl.size(); k++) sum += basis(k, 4, 2.5, t);
    printf("%.6f\n", sum);
    Pt p = uniformCubic(ctrl, 0, 0);
    printf("Uniform cubic segment 0 starts at (%.2f, %.2f) = (P0 + 4P1 + P2)/6\n", p.x, p.y);
    printf("Green: uniform cubic B-spline; orange: clamped (open-knot) cubic B-spline\n");

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("B-spline curves");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
