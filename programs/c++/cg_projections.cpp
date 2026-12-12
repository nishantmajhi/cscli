// Course: CSC214 Computer Graphics
// Unit 4.3: Projection Concepts - Orthographic, Oblique (Cavalier, Cabinet) and Perspective Projection
// Projects a 3D "house" onto the view plane z = 0 with our own formulas and
// draws the four results side by side:
//   orthographic   : (x, y, z) -> (x, y)
//   oblique        : x' = x + L1 z cos(phi), y' = y + L1 z sin(phi)
//                    (L1 = 1 cavalier, L1 = 1/2 cabinet)
//   perspective    : centre of projection at (0, 0, d) on the z axis:
//                    x' = x d / (d - z), y' = y d / (d - z)
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_projections.cpp -o cg_projections -lglut -lGLU -lGL && ./cg_projections
#include <GL/glut.h>
#include <cmath>
#include <cstdio>

// ------------------------- Projections (no OpenGL) -------------------------
struct Vec3 { double x, y, z; };
struct Vec2 { double x, y; };

Vec2 orthographic(Vec3 p) { return {p.x, p.y}; }
Vec2 oblique(Vec3 p, double L1, double phiDeg) {
    double phi = phiDeg * M_PI / 180;
    return {p.x + L1 * p.z * cos(phi), p.y + L1 * p.z * sin(phi)};
}
Vec2 perspective(Vec3 p, double d) {              // viewer at z = d looking toward -z
    double f = d / (d - p.z);
    return {p.x * f, p.y * f};
}
// ------------------------------ OpenGL display ------------------------------
// House: unit cube body (x,y in -1..1, z in -1..1 shifted back) plus a roof ridge
Vec3 V[10] = {{-1, -1, -1}, {1, -1, -1}, {1, 1, -1}, {-1, 1, -1},
              {-1, -1, -3}, {1, -1, -3}, {1, 1, -3}, {-1, 1, -3},
              {0, 2, -1}, {0, 2, -3}};
int E[][2] = {{0, 1}, {1, 2}, {2, 3}, {3, 0}, {4, 5}, {5, 6}, {6, 7}, {7, 4}, {0, 4}, {1, 5}, {2, 6}, {3, 7},
              {3, 8}, {2, 8}, {7, 9}, {6, 9}, {8, 9}};

void drawProjected(int panel, const char *title, Vec2 (*proj)(Vec3)) {
    int w = 320, h = 240;
    glViewport((panel % 2) * w, (1 - panel / 2) * h, w, h);
    glColor3f(0.3f, 0.3f, 0.3f);
    glBegin(GL_LINE_LOOP);
    glVertex2d(-3.99, -2.99); glVertex2d(3.99, -2.99); glVertex2d(3.99, 2.99); glVertex2d(-3.99, 2.99);
    glEnd();
    glColor3f(1, 1, 0.3f);
    glBegin(GL_LINES);
    for (auto &e : E) {
        Vec2 a = proj(V[e[0]]), b = proj(V[e[1]]);
        glVertex2d(a.x, a.y);
        glVertex2d(b.x, b.y);
    }
    glEnd();
    glColor3f(1, 1, 1);
    glRasterPos2d(-3.8, 2.6);
    for (const char *c = title; *c; c++) glutBitmapCharacter(GLUT_BITMAP_HELVETICA_12, *c);
}

Vec2 cavalier(Vec3 p) { return oblique(p, 1.0, 45); }
Vec2 cabinet(Vec3 p) { return oblique(p, 0.5, 45); }
Vec2 persp(Vec3 p) { return perspective(p, 3); }

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    drawProjected(0, "Orthographic (front view)", orthographic);
    drawProjected(1, "Oblique: cavalier (L1 = 1, 45 deg)", cavalier);
    drawProjected(2, "Oblique: cabinet (L1 = 1/2, 45 deg)", cabinet);
    drawProjected(3, "Perspective (COP at z = 3)", persp);
    glFlush();
}

int main(int argc, char **argv) {
    Vec3 p = {1, 1, -3};
    Vec2 a = orthographic(p), b = cavalier(p), c = cabinet(p), d = persp(p);
    printf("Point (1, 1, -3):\n  orthographic (%.3f, %.3f)\n  cavalier     (%.3f, %.3f)\n"
           "  cabinet      (%.3f, %.3f)\n  perspective  (%.3f, %.3f)  (farther points shrink)\n",
           a.x, a.y, b.x, b.y, c.x, c.y, d.x, d.y);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Parallel and perspective projections");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(-4, 4, -3, 3);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
