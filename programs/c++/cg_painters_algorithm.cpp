// Course: CSC214 Computer Graphics
// Unit 7.3: Visible Surface Detection - Depth Sorting Method (Painter's Algorithm)
// Polygons are sorted by depth (farthest first, using the average z after
// the viewing transformation) and painted in that order, so nearer
// polygons overwrite farther ones. No depth buffer is used. Press s to
// switch sorting off and see the wrong result; space pauses the rotation.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_painters_algorithm.cpp -o cg_painters_algorithm -lglut -lGLU -lGL && ./cg_painters_algorithm
#include <GL/glut.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>

// --------------------- Depth sorting algorithm (no OpenGL) ---------------------
struct Vec3 { double x, y, z; };
struct Polygon3 { std::vector<Vec3> v; float color[3]; };

double averageDepth(const Polygon3 &p) {
    double z = 0;
    for (Vec3 q : p.v) z += q.z;
    return z / p.v.size();
}

// Viewer looks along -z: smaller z = farther, so sort ascending to paint far ones first
void depthSort(std::vector<Polygon3> &polys) {
    std::sort(polys.begin(), polys.end(),
              [](const Polygon3 &a, const Polygon3 &b) { return averageDepth(a) < averageDepth(b); });
}

Vec3 rotY(Vec3 p, double a) { return {p.x * cos(a) + p.z * sin(a), p.y, -p.x * sin(a) + p.z * cos(a)}; }
Vec3 rotX(Vec3 p, double a) { return {p.x, p.y * cos(a) - p.z * sin(a), p.y * sin(a) + p.z * cos(a)}; }
// ------------------------------ OpenGL display ------------------------------
std::vector<Polygon3> scene;
double angle = 0.3;
bool sorting = true, paused = false;

void buildScene() {
    float c[6][3] = {{0.9f, 0.3f, 0.3f}, {0.3f, 0.9f, 0.3f}, {0.3f, 0.4f, 0.95f}, {0.95f, 0.85f, 0.2f}, {0.8f, 0.3f, 0.9f}, {0.3f, 0.9f, 0.9f}};
    for (int k = 0; k < 6; k++) {                // six parallel-ish cards at different depths
        double z = -1.5 + k * 0.6, x = -1.2 + (k % 3) * 0.9, y = -0.8 + (k % 2) * 0.7;
        Polygon3 p;
        p.v = {{x - 0.9, y - 0.7, z}, {x + 0.9, y - 0.7, z + 0.2}, {x + 0.9, y + 0.7, z + 0.2}, {x - 0.9, y + 0.7, z}};
        for (int i = 0; i < 3; i++) p.color[i] = c[k][i];
        scene.push_back(p);
    }
}

std::vector<Polygon3> viewTransformed() {
    std::vector<Polygon3> out = scene;
    for (Polygon3 &p : out)
        for (Vec3 &q : p.v) q = rotX(rotY(q, angle), 0.3);
    return out;
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    std::vector<Polygon3> polys = viewTransformed();
    if (sorting) depthSort(polys);
    for (const Polygon3 &p : polys) {             // paint back to front
        glColor3fv(p.color);
        glBegin(GL_POLYGON);
        for (Vec3 q : p.v) glVertex2d(q.x, q.y);
        glEnd();
        glColor3f(0, 0, 0);
        glBegin(GL_LINE_LOOP);
        for (Vec3 q : p.v) glVertex2d(q.x, q.y);
        glEnd();
    }
    glutSwapBuffers();
}

void timer(int) { if (!paused) { angle += 0.01; glutPostRedisplay(); } glutTimerFunc(30, timer, 0); }
void keyboard(unsigned char k, int, int) {
    if (k == 's') { sorting = !sorting; printf("Depth sorting %s\n", sorting ? "ON" : "OFF"); }
    if (k == ' ') paused = !paused;
    if (k == 27) exit(0);
    glutPostRedisplay();
}

int main(int argc, char **argv) {
    buildScene();
    std::vector<Polygon3> polys = viewTransformed();
    depthSort(polys);
    printf("Painting order (farthest first) at the start:\n");
    for (const Polygon3 &p : polys)
        printf("  colour (%.1f, %.1f, %.1f), average depth %.3f\n", p.color[0], p.color[1], p.color[2], averageDepth(p));

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Painter's algorithm (s: toggle sorting)");
    glClearColor(0.1f, 0.1f, 0.15f, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(-3.2, 3.2, -2.4, 2.4);
    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutTimerFunc(30, timer, 0);
    glutMainLoop();
    return 0;
}
