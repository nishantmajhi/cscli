// Course: CSC214 Computer Graphics
// Unit 5.2: Bezier Surfaces
// A bicubic Bezier patch P(u, v) = sum_j sum_k P(j,k) B(j,3)(v) B(k,3)(u)
// from a 4x4 grid of control points, evaluated by our own code and drawn
// as a wireframe mesh together with the control net. Rotates slowly.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_bezier_surface.cpp -o cg_bezier_surface -lglut -lGLU -lGL && ./cg_bezier_surface
#include <GL/glut.h>
#include <cstdio>

// ------------------------- Bezier patch (no OpenGL) -------------------------
struct Vec3 { double x, y, z; };

double bernstein3(int k, double u) {       // cubic Bernstein polynomials
    double v = 1 - u;
    switch (k) {
    case 0: return v * v * v;
    case 1: return 3 * u * v * v;
    case 2: return 3 * u * u * v;
    default: return u * u * u;
    }
}

Vec3 bezierPatch(const Vec3 cp[4][4], double u, double v) {
    Vec3 p = {0, 0, 0};
    for (int j = 0; j < 4; j++)
        for (int k = 0; k < 4; k++) {
            double b = bernstein3(j, v) * bernstein3(k, u);
            p.x += b * cp[j][k].x;
            p.y += b * cp[j][k].y;
            p.z += b * cp[j][k].z;
        }
    return p;
}
// ------------------------------ OpenGL display ------------------------------
Vec3 ctrl[4][4];
double angle = 30;
const int N = 16;                          // mesh resolution

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glLoadIdentity();
    gluLookAt(0, 5, 7, 0, 0, 0, 0, 1, 0);
    glRotated(angle, 0, 1, 0);
    glColor3f(1, 0.4f, 0.4f);              // control net
    for (int j = 0; j < 4; j++) {
        glBegin(GL_LINE_STRIP);
        for (int k = 0; k < 4; k++) glVertex3d(ctrl[j][k].x, ctrl[j][k].y, ctrl[j][k].z);
        glEnd();
        glBegin(GL_LINE_STRIP);
        for (int k = 0; k < 4; k++) glVertex3d(ctrl[k][j].x, ctrl[k][j].y, ctrl[k][j].z);
        glEnd();
    }
    glColor3f(0.3f, 0.9f, 1);              // surface mesh: lines of constant u and v
    for (int i = 0; i <= N; i++) {
        glBegin(GL_LINE_STRIP);
        for (int k = 0; k <= N; k++) { Vec3 p = bezierPatch(ctrl, k / (double)N, i / (double)N); glVertex3d(p.x, p.y, p.z); }
        glEnd();
        glBegin(GL_LINE_STRIP);
        for (int k = 0; k <= N; k++) { Vec3 p = bezierPatch(ctrl, i / (double)N, k / (double)N); glVertex3d(p.x, p.y, p.z); }
        glEnd();
    }
    glutSwapBuffers();
}

void timer(int) { angle += 0.7; glutPostRedisplay(); glutTimerFunc(30, timer, 0); }

int main(int argc, char **argv) {
    double heights[4][4] = {{0, 1, 1, 0}, {1, 3, -1, 0.5}, {0.5, -1, 3, 1}, {0, 0.5, 1, 0}};
    for (int j = 0; j < 4; j++)
        for (int k = 0; k < 4; k++) ctrl[j][k] = {k * 1.5 - 2.25, heights[j][k], j * 1.5 - 2.25};
    Vec3 c = bezierPatch(ctrl, 0.5, 0.5), corner = bezierPatch(ctrl, 0, 0);
    printf("P(0, 0) = (%.2f, %.2f, %.2f) equals control point P00\n", corner.x, corner.y, corner.z);
    printf("P(0.5, 0.5) = (%.3f, %.3f, %.3f)\n", c.x, c.y, c.z);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Bicubic Bezier surface patch");
    glClearColor(0, 0, 0, 1);
    glEnable(GL_DEPTH_TEST);
    glMatrixMode(GL_PROJECTION);
    gluPerspective(40, 640.0 / 480, 0.5, 50);
    glMatrixMode(GL_MODELVIEW);
    glutDisplayFunc(display);
    glutTimerFunc(30, timer, 0);
    glutMainLoop();
    return 0;
}
