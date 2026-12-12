// Course: CSC214 Computer Graphics
// Unit 3.1-3.2: Two-Dimensional Geometric Transformations - 2D Reflection
// Reflects the object about the x axis, the y axis, the origin and the
// line y = x, each with its own 3x3 matrix (drawn in different colours).
// The original object is white, the transformed one coloured; axes pass
// through the origin at the window centre. Vertices are printed to stdout.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_2d_reflection.cpp -o cg_2d_reflection -lglut -lGLU -lGL && ./cg_2d_reflection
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

// Reflection matrices
const Matrix aboutXAxis = {{1, 0, 0}, {0, -1, 0}, {0, 0, 1}};
const Matrix aboutYAxis = {{-1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
const Matrix aboutOrigin = {{-1, 0, 0}, {0, -1, 0}, {0, 0, 1}};
const Matrix aboutYEqualsX = {{0, 1, 0}, {1, 0, 0}, {0, 0, 1}};
// ------------------------------ OpenGL display ------------------------------
std::vector<Point> original = {{20, 20}, {120, 20}, {120, 90}, {70, 140}, {20, 90}};  // a house
std::vector<Point> result;
std::vector<Point> rY, rO, rXY;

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
    glColor3f(0.3f, 0.3f, 0.3f);                      // the line y = x
    glBegin(GL_LINES); glVertex2i(-240, -240); glVertex2i(240, 240); glEnd();
    glColor3f(0.2f, 1, 0.2f); drawShape(rY);           // about y axis: green
    glColor3f(0.3f, 0.6f, 1); drawShape(rO);           // about origin: blue
    glColor3f(1, 1, 0.2f); drawShape(rXY);             // about y = x: yellow
    glLineWidth(2);
    glColor3f(1, 1, 1);
    drawShape(original);
    glColor3f(1, 0.2f, 0.2f);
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
    result = transform(aboutXAxis, original);         // about x axis: red
    rY = transform(aboutYAxis, original);
    rO = transform(aboutOrigin, original);
    rXY = transform(aboutYEqualsX, original);
    printShape("About y axis ", rY);
    printShape("About origin ", rO);
    printShape("About y = x  ", rXY);
    printf("About x axis (red) is printed as 'Transformed' below\n");
    printShape("Original   ", original);
    printShape("Transformed", result);

    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("2D Reflection");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(-320, 320, -240, 240);                 // origin at the centre
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
