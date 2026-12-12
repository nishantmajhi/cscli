// Course: CSC214 Computer Graphics
// Unit 3.1-3.2: Two-Dimensional Geometric Transformations - 2D Rotation
// Rotates the object about the origin by theta (counter-clockwise positive):
// x' = x cos t - y sin t, y' = x sin t + y cos t.  Optional argument: angle in degrees (default 60).
// The original object is white, the transformed one coloured; axes pass
// through the origin at the window centre. Vertices are printed to stdout.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_2d_rotation.cpp -o cg_2d_rotation -lglut -lGLU -lGL && ./cg_2d_rotation [degrees]
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>

// ------------------ Transformation algorithm (no OpenGL) ------------------
struct Point { double x, y; };
typedef double Matrix[3][3];

// P' = M * P using homogeneous coordinates (x, y, 1)
Point apply(const Matrix m, Point p) {
    return {m[0][0] * p.x + m[0][1] * p.y + m[0][2],
            m[1][0] * p.x + m[1][1] * p.y + m[1][2]};
}

std::vector<Point> transform(const Matrix m, const std::vector<Point> &shape) {
    std::vector<Point> out;
    for (const Point &p : shape) out.push_back(apply(m, p));
    return out;
}

void rotationMatrix(Matrix m, double degrees) {
    double t = degrees * M_PI / 180, c = cos(t), s = sin(t);
    double r[3][3] = {{c, -s, 0}, {s, c, 0}, {0, 0, 1}};
    for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) m[i][j] = r[i][j];
}
// ------------------------------ OpenGL display ------------------------------
std::vector<Point> original = {{20, 20}, {120, 20}, {120, 90}, {70, 140}, {20, 90}};  // a house
std::vector<Point> result;
double angle = 60;
std::vector<std::vector<Point>> steps;   // intermediate positions

void drawShape(const std::vector<Point> &s) {
    glBegin(GL_LINE_LOOP);
    for (const Point &p : s) glVertex2d(p.x, p.y);
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(0.4f, 0.4f, 0.4f);                      // axes
    glBegin(GL_LINES);
    glVertex2i(-320, 0); glVertex2i(320, 0);
    glVertex2i(0, -240); glVertex2i(0, 240);
    glEnd();
    glColor3f(0.2f, 0.3f, 0.5f);                      // faint intermediate rotations
    for (auto &s : steps) drawShape(s);
    glLineWidth(2);
    glColor3f(1, 1, 1);
    drawShape(original);
    glColor3f(0.3f, 0.7f, 1);
    drawShape(result);
    glLineWidth(1);
    glFlush();
}

void printShape(const char *label, const std::vector<Point> &s) {
    printf("%s:", label);
    for (const Point &p : s) printf(" (%.1f, %.1f)", p.x, p.y);
    printf("\n");
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    if (argc == 2) angle = atof(argv[1]);
    Matrix m;
    rotationMatrix(m, angle);
    result = transform(m, original);
    for (int k = 1; k < 4; k++) {
        Matrix mk;
        rotationMatrix(mk, angle * k / 4);
        steps.push_back(transform(mk, original));
    }
    printf("Rotation about the origin by %.1f degrees\n", angle);
    printShape("Original   ", original);
    printShape("Transformed", result);

    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("2D Rotation");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(-320, 320, -240, 240);                 // origin at the centre
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
