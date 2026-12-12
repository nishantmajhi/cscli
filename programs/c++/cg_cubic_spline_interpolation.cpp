// Course: CSC214 Computer Graphics
// Unit 5.2: Spline Representation - Natural Cubic Spline Interpolation
// Fits a curve that passes THROUGH every data point with C2 continuity.
// The second derivatives M_i at the knots are found by solving the
// tridiagonal system h(i-1)M(i-1) + 2(h(i-1)+h(i))M(i) + h(i)M(i+1) = 6(...)
// with M_0 = M_n = 0 (natural end conditions), using the Thomas algorithm.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_cubic_spline_interpolation.cpp -o cg_cubic_spline_interpolation -lglut -lGLU -lGL && ./cg_cubic_spline_interpolation
#include <GL/glut.h>
#include <cstdio>
#include <vector>

// ------------------- Natural cubic spline (no OpenGL) -------------------
struct NaturalSpline {
    std::vector<double> x, y, M;              // knots, values, second derivatives

    NaturalSpline(const std::vector<double> &xs, const std::vector<double> &ys) : x(xs), y(ys), M(xs.size(), 0) {
        int n = x.size() - 1;
        std::vector<double> h(n), a(n + 1), b(n + 1), c(n + 1), d(n + 1);
        for (int i = 0; i < n; i++) h[i] = x[i + 1] - x[i];
        for (int i = 1; i < n; i++) {         // tridiagonal system for M1..M(n-1)
            a[i] = h[i - 1];
            b[i] = 2 * (h[i - 1] + h[i]);
            c[i] = h[i];
            d[i] = 6 * ((y[i + 1] - y[i]) / h[i] - (y[i] - y[i - 1]) / h[i - 1]);
        }
        for (int i = 2; i < n; i++) {         // forward elimination
            double m = a[i] / b[i - 1];
            b[i] -= m * c[i - 1];
            d[i] -= m * d[i - 1];
        }
        for (int i = n - 1; i >= 1; i--)      // back substitution
            M[i] = (d[i] - (i + 1 < n ? c[i] * M[i + 1] : 0)) / b[i];
    }

    double operator()(double t) const {
        size_t i = 0;
        while (i + 2 < x.size() && t > x[i + 1]) i++;
        double h = x[i + 1] - x[i], A = (x[i + 1] - t) / h, B = (t - x[i]) / h;
        return A * y[i] + B * y[i + 1] + ((A * A * A - A) * M[i] + (B * B * B - B) * M[i + 1]) * h * h / 6;
    }
};
// ------------------------------ OpenGL display ------------------------------
std::vector<double> xs = {40, 120, 200, 300, 380, 470, 600}, ys = {200, 380, 150, 300, 100, 350, 240};

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    NaturalSpline s(xs, ys);
    glColor3f(0.4f, 0.4f, 0.6f);                 // straight-line interpolation for comparison
    glBegin(GL_LINE_STRIP);
    for (size_t i = 0; i < xs.size(); i++) glVertex2d(xs[i], ys[i]);
    glEnd();
    glLineWidth(2);
    glColor3f(0.3f, 0.9f, 1);
    glBegin(GL_LINE_STRIP);
    for (double t = xs.front(); t <= xs.back(); t += 1) glVertex2d(t, s(t));
    glEnd();
    glLineWidth(1);
    glPointSize(8);
    glColor3f(1, 0.3f, 0.3f);
    glBegin(GL_POINTS);
    for (size_t i = 0; i < xs.size(); i++) glVertex2d(xs[i], ys[i]);
    glEnd();
    glFlush();
}

int main(int argc, char **argv) {
    NaturalSpline s(xs, ys);
    printf("Second derivatives at the knots (natural spline, M0 = Mn = 0):\n");
    for (size_t i = 0; i < xs.size(); i++) printf("  x = %5.0f  y = %5.0f  M = %9.5f   S(x) = %.2f\n", xs[i], ys[i], s.M[i], s(xs[i]));
    printf("S(250) = %.3f, S(520) = %.3f\n", s(250), s(520));

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Natural cubic spline interpolation");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
