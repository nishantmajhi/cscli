// Course: CSC214 Computer Graphics
// Unit 3.2: Homogeneous Coordinates and 2D Composite Transformations
// Builds composite matrices by multiplying basic ones: rotation about an
// arbitrary pivot (T(xp,yp) R(theta) T(-xp,-yp)), scaling about a fixed
// point, reflection about an arbitrary line y = mx + c, and a
// transformation between two coordinate systems. Animation: press space to
// rotate the triangle about its pivot step by step.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_2d_composite_transformation.cpp -o cg_2d_composite_transformation -lglut -lGLU -lGL && ./cg_2d_composite_transformation
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>

// ------------------ Matrix algebra (no OpenGL) ------------------
struct Point { double x, y; };
struct Mat { double m[3][3]; };

Mat identity() { return {{{1, 0, 0}, {0, 1, 0}, {0, 0, 1}}}; }
Mat translate(double tx, double ty) { return {{{1, 0, tx}, {0, 1, ty}, {0, 0, 1}}}; }
Mat rotate(double deg) {
    double t = deg * M_PI / 180;
    return {{{cos(t), -sin(t), 0}, {sin(t), cos(t), 0}, {0, 0, 1}}};
}
Mat scale(double sx, double sy) { return {{{sx, 0, 0}, {0, sy, 0}, {0, 0, 1}}}; }
Mat reflectX() { return {{{1, 0, 0}, {0, -1, 0}, {0, 0, 1}}}; }

Mat operator*(const Mat &a, const Mat &b) {          // matrix product
    Mat r{};
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 3; j++)
            for (int k = 0; k < 3; k++) r.m[i][j] += a.m[i][k] * b.m[k][j];
    return r;
}
Point operator*(const Mat &a, Point p) {
    return {a.m[0][0] * p.x + a.m[0][1] * p.y + a.m[0][2], a.m[1][0] * p.x + a.m[1][1] * p.y + a.m[1][2]};
}
std::vector<Point> transformShape(const Mat &m, const std::vector<Point> &s) {
    std::vector<Point> r;
    for (Point p : s) r.push_back(m * p);
    return r;
}

// Rightmost matrix is applied first
Mat rotateAboutPivot(double deg, Point p) { return translate(p.x, p.y) * rotate(deg) * translate(-p.x, -p.y); }
Mat scaleAboutFixedPoint(double sx, double sy, Point f) { return translate(f.x, f.y) * scale(sx, sy) * translate(-f.x, -f.y); }
Mat reflectAboutLine(double m, double c) {           // line y = m x + c
    double angle = atan(m) * 180 / M_PI;
    return translate(0, c) * rotate(angle) * reflectX() * rotate(-angle) * translate(0, -c);
}
// Coordinates of a point in a new system whose origin is o and x axis is at angle deg
Mat toNewCoordinateSystem(Point o, double deg) { return rotate(-deg) * translate(-o.x, -o.y); }

void printMat(const char *name, const Mat &a) {
    printf("%s:\n", name);
    for (int i = 0; i < 3; i++) printf("  [%8.3f %8.3f %8.3f]\n", a.m[i][0], a.m[i][1], a.m[i][2]);
}
// ------------------------------ OpenGL display ------------------------------
std::vector<Point> tri = {{100, 60}, {200, 60}, {150, 160}};
Point pivot = {100, 60};
double currentAngle = 0;
std::vector<Point> square = {{-250, -200}, {-170, -200}, {-170, -120}, {-250, -120}};
Point fixedPt = {-250, -200};
std::vector<Point> flag = {{-200, 50}, {-120, 50}, {-120, 100}};

void draw(const std::vector<Point> &s) {
    glBegin(GL_LINE_LOOP);
    for (Point p : s) glVertex2d(p.x, p.y);
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(0.35f, 0.35f, 0.35f);
    glBegin(GL_LINES);
    glVertex2i(-320, 0); glVertex2i(320, 0); glVertex2i(0, -240); glVertex2i(0, 240);
    glVertex2d(-320, 0.5 * -320 + 40); glVertex2d(320, 0.5 * 320 + 40);   // the line y = 0.5x + 40
    glEnd();

    glColor3f(1, 1, 1); draw(tri);                       // rotation about pivot
    glColor3f(0.2f, 1, 0.3f); draw(transformShape(rotateAboutPivot(currentAngle, pivot), tri));
    glPointSize(6); glColor3f(1, 0, 0);
    glBegin(GL_POINTS); glVertex2d(pivot.x, pivot.y); glVertex2d(fixedPt.x, fixedPt.y); glEnd();

    glColor3f(1, 1, 1); draw(square);                    // scaling about fixed point
    glColor3f(1, 0.6f, 0.2f); draw(transformShape(scaleAboutFixedPoint(2, 1.5, fixedPt), square));

    glColor3f(1, 1, 1); draw(flag);                      // reflection about y = 0.5x + 40
    glColor3f(0.4f, 0.6f, 1); draw(transformShape(reflectAboutLine(0.5, 40), flag));
    glFlush();
}

void keyboard(unsigned char key, int, int) {
    if (key == ' ') { currentAngle += 15; glutPostRedisplay(); }
    if (key == 27) exit(0);
}

int main(int argc, char **argv) {
    printMat("Rotation by 90 about pivot (100, 60) = T(100,60) R(90) T(-100,-60)", rotateAboutPivot(90, pivot));
    printMat("Scaling (2, 1.5) about fixed point (-250, -200)", scaleAboutFixedPoint(2, 1.5, fixedPt));
    printMat("Reflection about y = 0.5x + 40", reflectAboutLine(0.5, 40));
    Point q = toNewCoordinateSystem({50, 50}, 30) * Point{100, 100};
    printf("Point (100, 100) in a system with origin (50, 50) rotated 30 degrees: (%.3f, %.3f)\n", q.x, q.y);
    Mat a = rotate(30) * translate(50, 0), b = translate(50, 0) * rotate(30);
    Point pa = a * Point{10, 0}, pb = b * Point{10, 0};
    printf("Order matters: R*T maps (10,0) to (%.2f, %.2f) but T*R maps it to (%.2f, %.2f)\n", pa.x, pa.y, pb.x, pb.y);
    currentAngle = 90;
    printf("Press space to rotate the triangle 15 more degrees about its pivot.\n");

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("2D composite transformations");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(-320, 320, -240, 240);
    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutMainLoop();
    return 0;
}
