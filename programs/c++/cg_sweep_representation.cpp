// Course: CSC214 Computer Graphics
// Unit 6.1: Sweep Representations
// Generates solids by sweeping a 2D profile: a translational sweep moves a
// polygon (a letter "L") along a vector to make a prism; a rotational sweep
// revolves a profile curve about the y axis to make a vase. The mesh
// vertices are computed by our code and drawn as wireframes.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_sweep_representation.cpp -o cg_sweep_representation -lglut -lGLU -lGL && ./cg_sweep_representation
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <vector>

// ----------------------------- Sweeps (no OpenGL) -----------------------------
struct Vec3 { double x, y, z; };
struct P2 { double x, y; };
typedef std::vector<std::vector<Vec3>> Mesh;     // rows of vertices

// Translational sweep: copy the profile at 'steps' positions along dir
Mesh translationalSweep(const std::vector<P2> &profile, Vec3 dir, int steps) {
    Mesh m;
    for (int s = 0; s <= steps; s++) {
        double t = (double)s / steps;
        std::vector<Vec3> row;
        for (P2 p : profile) row.push_back({p.x + t * dir.x, p.y + t * dir.y, t * dir.z});
        m.push_back(row);
    }
    return m;
}

// Rotational sweep: rotate the profile (in the xy plane) about the y axis
Mesh rotationalSweep(const std::vector<P2> &profile, int steps) {
    Mesh m;
    for (int s = 0; s <= steps; s++) {
        double a = 2 * M_PI * s / steps;
        std::vector<Vec3> row;
        for (P2 p : profile) row.push_back({p.x * cos(a), p.y, -p.x * sin(a)});
        m.push_back(row);
    }
    return m;
}
// ------------------------------ OpenGL display ------------------------------
Mesh prism, vase;
double spin = 0;

void drawMesh(const Mesh &m, bool closedProfile) {
    for (const auto &row : m) {                  // copies of the profile
        glBegin(closedProfile ? GL_LINE_LOOP : GL_LINE_STRIP);
        for (Vec3 v : row) glVertex3d(v.x, v.y, v.z);
        glEnd();
    }
    for (size_t j = 0; j < m[0].size(); j++) {   // sweep paths of each profile vertex
        glBegin(GL_LINE_STRIP);
        for (const auto &row : m) glVertex3d(row[j].x, row[j].y, row[j].z);
        glEnd();
    }
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glLoadIdentity();
    gluLookAt(0, 3, 9, 0, 0, 0, 0, 1, 0);
    glPushMatrix();
    glTranslated(-2.3, -0.8, 0);
    glRotated(spin, 0, 1, 0);
    glColor3f(1, 0.7f, 0.2f);
    drawMesh(prism, true);
    glPopMatrix();
    glPushMatrix();
    glTranslated(2.3, -1.5, 0);
    glRotated(spin, 0, 1, 0);
    glColor3f(0.3f, 0.9f, 1);
    drawMesh(vase, false);
    glPopMatrix();
    glutSwapBuffers();
}

void timer(int) { spin += 1; glutPostRedisplay(); glutTimerFunc(30, timer, 0); }

int main(int argc, char **argv) {
    std::vector<P2> L = {{0, 0}, {1.2, 0}, {1.2, 0.4}, {0.4, 0.4}, {0.4, 1.8}, {0, 1.8}};
    prism = translationalSweep(L, {0, 0, -1.5}, 3);
    std::vector<P2> profile;
    for (int i = 0; i <= 12; i++) {             // vase outline r(y)
        double y = i * 0.25;
        profile.push_back({0.6 + 0.5 * sin(y * 1.6) + 0.15 * y, y});
    }
    vase = rotationalSweep(profile, 24);
    printf("Translational sweep: %zu profile copies x %zu vertices\n", prism.size(), prism[0].size());
    printf("Rotational sweep   : %zu profile copies x %zu vertices\n", vase.size(), vase[0].size());

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Sweep representations: translational (left), rotational (right)");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluPerspective(45, 640.0 / 480, 0.5, 50);
    glMatrixMode(GL_MODELVIEW);
    glutDisplayFunc(display);
    glutTimerFunc(30, timer, 0);
    glutMainLoop();
    return 0;
}
