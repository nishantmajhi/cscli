// Course: CSC214 Computer Graphics
// Unit 5.3: Quadric Surfaces - Sphere and Ellipsoid
// Generates wireframes from the parametric equations
//   sphere   : x = r cos(phi) cos(theta), y = r cos(phi) sin(theta), z = r sin(phi)
//   ellipsoid: x = rx cos(phi) cos(theta), y = ry cos(phi) sin(theta), z = rz sin(phi)
// with -90 <= phi <= 90 (latitude) and -180 <= theta <= 180 (longitude), and
// compares them with the library quadrics gluSphere / glutWireTorus.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_quadric_surfaces.cpp -o cg_quadric_surfaces -lglut -lGLU -lGL && ./cg_quadric_surfaces
#include <GL/glut.h>
#include <cmath>
#include <cstdio>

// ------------------------ Parametric quadrics (no OpenGL) ------------------------
struct Vec3 { double x, y, z; };

Vec3 ellipsoidPoint(double rx, double ry, double rz, double phi, double theta) {
    return {rx * cos(phi) * cos(theta), ry * cos(phi) * sin(theta), rz * sin(phi)};
}
// A sphere is an ellipsoid with rx = ry = rz = r
Vec3 spherePoint(double r, double phi, double theta) { return ellipsoidPoint(r, r, r, phi, theta); }
// ------------------------------ OpenGL display ------------------------------
double spin = 0;

void wireEllipsoid(double rx, double ry, double rz, int stacks, int slices) {
    for (int i = 1; i < stacks; i++) {                    // latitude circles
        double phi = -M_PI / 2 + M_PI * i / stacks;
        glBegin(GL_LINE_LOOP);
        for (int j = 0; j < slices; j++) {
            Vec3 p = ellipsoidPoint(rx, ry, rz, phi, 2 * M_PI * j / slices);
            glVertex3d(p.x, p.y, p.z);
        }
        glEnd();
    }
    for (int j = 0; j < slices; j++) {                    // longitude half-circles
        double theta = 2 * M_PI * j / slices;
        glBegin(GL_LINE_STRIP);
        for (int i = 0; i <= stacks; i++) {
            Vec3 p = ellipsoidPoint(rx, ry, rz, -M_PI / 2 + M_PI * i / stacks, theta);
            glVertex3d(p.x, p.y, p.z);
        }
        glEnd();
    }
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glLoadIdentity();
    gluLookAt(0, 2, 10, 0, 0, 0, 0, 1, 0);

    glPushMatrix();                                       // our sphere
    glTranslated(-3.2, 1.3, 0);
    glRotated(-90, 1, 0, 0);
    glRotated(spin, 0, 0, 1);
    glColor3f(0.3f, 0.9f, 1);
    wireEllipsoid(1.3, 1.3, 1.3, 12, 20);
    glPopMatrix();

    glPushMatrix();                                       // our ellipsoid
    glTranslated(0.3, 1.3, 0);
    glRotated(-90, 1, 0, 0);
    glRotated(spin, 0, 0, 1);
    glColor3f(1, 0.8f, 0.2f);
    wireEllipsoid(2.0, 1.0, 1.3, 12, 20);
    glPopMatrix();

    glPushMatrix();                                       // library quadric objects
    glTranslated(-2, -1.8, 0);
    glRotated(spin, 0, 1, 0);
    glColor3f(0.5f, 1, 0.5f);
    GLUquadric *q = gluNewQuadric();
    gluQuadricDrawStyle(q, GLU_LINE);
    gluSphere(q, 1.0, 16, 10);
    gluDeleteQuadric(q);
    glPopMatrix();

    glPushMatrix();
    glTranslated(2, -1.8, 0);
    glRotated(spin, 1, 1, 0);
    glColor3f(1, 0.5f, 0.8f);
    glutWireTorus(0.35, 1.0, 10, 24);
    glPopMatrix();
    glutSwapBuffers();
}

void timer(int) { spin += 1; glutPostRedisplay(); glutTimerFunc(30, timer, 0); }

int main(int argc, char **argv) {
    Vec3 p = spherePoint(2, M_PI / 4, M_PI / 3);
    printf("Sphere r = 2 at phi = 45, theta = 60: (%.3f, %.3f, %.3f), distance from centre %.3f\n",
           p.x, p.y, p.z, sqrt(p.x * p.x + p.y * p.y + p.z * p.z));
    Vec3 e = ellipsoidPoint(2, 1, 1.3, M_PI / 6, M_PI / 4);
    printf("Ellipsoid (2, 1, 1.3) point (%.3f, %.3f, %.3f): x^2/rx^2 + y^2/ry^2 + z^2/rz^2 = %.3f\n",
           e.x, e.y, e.z, e.x * e.x / 4 + e.y * e.y / 1 + e.z * e.z / 1.69);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Quadric surfaces: sphere, ellipsoid (top: own code, bottom: GLU/GLUT)");
    glClearColor(0, 0, 0, 1);
    glEnable(GL_DEPTH_TEST);
    glMatrixMode(GL_PROJECTION);
    gluPerspective(45, 640.0 / 480, 0.5, 50);
    glMatrixMode(GL_MODELVIEW);
    glutDisplayFunc(display);
    glutTimerFunc(30, timer, 0);
    glutMainLoop();
    return 0;
}
