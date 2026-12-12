// Course: CSC214 Computer Graphics
// Unit 7.2: Visible Surface Detection - Back-Face Detection
// For each polygon of a convex solid the outward normal N is computed; in
// viewing coordinates with the viewer looking along -z, a face is a back
// face when N . V >= 0 with V the viewing direction (0, 0, -1), i.e. when
// the normal's z component C <= 0. Only front faces are drawn - no depth
// buffer is used. Press b to also show the culled faces as red outlines,
// space to pause the rotation.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_back_face_detection.cpp -o cg_back_face_detection -lglut -lGLU -lGL && ./cg_back_face_detection
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>

// ----------------------- Back-face detection (no OpenGL) -----------------------
struct Vec3 { double x, y, z; };
Vec3 sub(Vec3 a, Vec3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
Vec3 cross(Vec3 a, Vec3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
double dot(Vec3 a, Vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }

// Vertices of each face are counter-clockwise when seen from outside
bool isBackFace(const std::vector<Vec3> &face, Vec3 viewDir) {
    Vec3 N = cross(sub(face[1], face[0]), sub(face[2], face[0]));
    return dot(N, viewDir) >= 0;     // normal points away from the viewer
}

Vec3 rotateXY(Vec3 p, double ax, double ay) {
    double y = p.y * cos(ax) - p.z * sin(ax), z = p.y * sin(ax) + p.z * cos(ax);
    double x = p.x * cos(ay) + z * sin(ay);
    z = -p.x * sin(ay) + z * cos(ay);
    return {x, y, z};
}
// ------------------------------ OpenGL display ------------------------------
// A triangular prism with a pyramid cap ("house") - convex
std::vector<Vec3> V = {{-1, -1, 1}, {1, -1, 1}, {1, 0.5, 1}, {0, 1.5, 1}, {-1, 0.5, 1},
                       {-1, -1, -1}, {1, -1, -1}, {1, 0.5, -1}, {0, 1.5, -1}, {-1, 0.5, -1}};
std::vector<std::vector<int>> F = {{0, 1, 2, 3, 4}, {5, 9, 8, 7, 6}, {0, 5, 6, 1}, {1, 6, 7, 2},
                                   {2, 7, 8, 3}, {3, 8, 9, 4}, {4, 9, 5, 0}};
float colors[7][3] = {{0.9f, 0.3f, 0.3f}, {0.3f, 0.9f, 0.3f}, {0.3f, 0.4f, 0.9f}, {0.9f, 0.9f, 0.3f},
                      {0.9f, 0.3f, 0.9f}, {0.3f, 0.9f, 0.9f}, {0.9f, 0.6f, 0.2f}};
double ax = 0.4, ay = 0.6;
bool showBack = false, paused = false;

int drawSolid(bool print) {
    Vec3 viewDir = {0, 0, -1};
    int visible = 0;
    for (size_t f = 0; f < F.size(); f++) {
        std::vector<Vec3> face;
        for (int i : F[f]) face.push_back(rotateXY(V[i], ax, ay));
        bool back = isBackFace(face, viewDir);
        if (print) printf("  face %zu: %s\n", f, back ? "back face (culled)" : "visible");
        if (!back) {
            visible++;
            glColor3fv(colors[f]);
            glBegin(GL_POLYGON);
            for (Vec3 p : face) glVertex2d(p.x, p.y);   // orthographic: drop z
            glEnd();
        } else if (showBack) {
            glColor3f(1, 0, 0);
            glBegin(GL_LINE_LOOP);
            for (Vec3 p : face) glVertex2d(p.x, p.y);
            glEnd();
        }
    }
    return visible;
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);          // note: no depth buffer at all
    drawSolid(false);
    glutSwapBuffers();
}

void timer(int) {
    if (!paused) { ay += 0.02; ax += 0.007; glutPostRedisplay(); }
    glutTimerFunc(30, timer, 0);
}

void keyboard(unsigned char k, int, int) {
    if (k == 'b') showBack = !showBack;
    if (k == ' ') paused = !paused;
    if (k == 27) exit(0);
    glutPostRedisplay();
}

int main(int argc, char **argv) {
    printf("Face classification at the starting orientation:\n");
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Back-face detection (b: show culled faces, space: pause)");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(-3.2, 3.2, -2.4, 2.4);
    int n = drawSolid(true);
    printf("%d of %zu faces are drawn\n", n, F.size());
    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutTimerFunc(30, timer, 0);
    glutMainLoop();
    return 0;
}
