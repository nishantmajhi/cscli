// Course: CSC214 Computer Graphics
// Unit 6.3: Octree Representation of Solids
// Recursively subdivides a cube into eight octants. An octant completely
// inside the solid is a FULL leaf, completely outside an EMPTY leaf, and
// partially inside it is subdivided again (up to a maximum depth). The
// solid here is a sphere; full leaves are drawn as cubes coloured by depth.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_octree.cpp -o cg_octree -lglut -lGLU -lGL && ./cg_octree
#include <GL/glut.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <memory>

// ---------------------------- Octree (no OpenGL) ----------------------------
enum State { EMPTY, FULL, PARTIAL };

struct OctNode {
    double cx, cy, cz, half;                  // cube centre and half size
    State state;
    std::unique_ptr<OctNode> child[8];
};

const double R = 1.0;                         // sphere radius, centred at the origin

// Classify a cube against the sphere using its nearest and farthest points
State classify(double cx, double cy, double cz, double h) {
    double near2 = 0, far2 = 0;
    double c[3] = {cx, cy, cz};
    for (double v : c) {
        double lo = v - h, hi = v + h;
        double nearest = std::max(lo, std::min(0.0, hi));
        double farthest = std::max(std::fabs(lo), std::fabs(hi));
        near2 += nearest * nearest;
        far2 += farthest * farthest;
    }
    if (far2 <= R * R) return FULL;
    if (near2 > R * R) return EMPTY;
    return PARTIAL;
}

std::unique_ptr<OctNode> build(double cx, double cy, double cz, double h, int depth, int maxDepth) {
    auto n = std::make_unique<OctNode>();
    n->cx = cx; n->cy = cy; n->cz = cz; n->half = h;
    n->state = classify(cx, cy, cz, h);
    if (n->state == PARTIAL && depth < maxDepth) {
        for (int i = 0; i < 8; i++) {         // octant i: bit 0 -> x, bit 1 -> y, bit 2 -> z
            double q = h / 2;
            n->child[i] = build(cx + ((i & 1) ? q : -q), cy + ((i & 2) ? q : -q), cz + ((i & 4) ? q : -q), q, depth + 1, maxDepth);
        }
    } else if (n->state == PARTIAL) {
        // at maximum depth a partial cell is called full if its centre is inside
        n->state = (cx * cx + cy * cy + cz * cz <= R * R) ? FULL : EMPTY;
    }
    return n;
}

void count(const OctNode *n, int &full, int &empty, int &internal, double &volume) {
    if (n->child[0]) {
        internal++;
        for (auto &c : n->child) count(c.get(), full, empty, internal, volume);
    } else if (n->state == FULL) { full++; volume += 8 * n->half * n->half * n->half; }
    else empty++;
}
// ------------------------------ OpenGL display ------------------------------
std::unique_ptr<OctNode> root;
double spin = 20;

void drawLeaves(const OctNode *n, int depth) {
    if (n->child[0]) { for (auto &c : n->child) drawLeaves(c.get(), depth + 1); return; }
    if (n->state != FULL) return;
    glPushMatrix();
    glTranslated(n->cx, n->cy, n->cz);
    glColor3f(0.2f + 0.2f * depth, 0.9f - 0.15f * depth, 1 - 0.18f * depth);
    glutSolidCube(2 * n->half * 0.96);
    glPopMatrix();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glLoadIdentity();
    gluLookAt(2.2, 1.8, 2.6, 0, 0, 0, 0, 1, 0);
    glRotated(spin, 0, 1, 0);
    glEnable(GL_CLIP_PLANE0);                 // cut away the front half to see inside
    GLdouble plane[4] = {0, 0, -1, 0.0};
    glClipPlane(GL_CLIP_PLANE0, plane);
    drawLeaves(root.get(), 0);
    glDisable(GL_CLIP_PLANE0);
    glColor3f(0.5f, 0.5f, 0.5f);
    glutWireCube(2);
    glutSwapBuffers();
}

void timer(int) { spin += 0.6; glutPostRedisplay(); glutTimerFunc(30, timer, 0); }

int main(int argc, char **argv) {
    for (int d = 1; d <= 5; d++) {
        auto t = build(0, 0, 0, 1, 0, d);
        int full = 0, empty = 0, internal = 0;
        double vol = 0;
        count(t.get(), full, empty, internal, vol);
        printf("max depth %d: %4d full leaves, %4d empty leaves, %3d internal nodes, volume %.4f (sphere %.4f)\n",
               d, full, empty, internal, vol, 4.0 / 3 * M_PI);
    }
    root = build(0, 0, 0, 1, 0, 4);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Octree representation of a sphere (front half cut away)");
    glClearColor(0.05f, 0.05f, 0.1f, 1);
    glEnable(GL_DEPTH_TEST);
    glEnable(GL_LIGHTING);
    glEnable(GL_LIGHT0);
    glEnable(GL_COLOR_MATERIAL);
    glMatrixMode(GL_PROJECTION);
    gluPerspective(45, 640.0 / 480, 0.1, 50);
    glMatrixMode(GL_MODELVIEW);
    glutDisplayFunc(display);
    glutTimerFunc(30, timer, 0);
    glutMainLoop();
    return 0;
}
