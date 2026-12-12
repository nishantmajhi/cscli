// Course: CSC214 Computer Graphics
// Unit 4.1-4.2: 3D Translation, Rotation, Scaling, Reflection, Shearing and Composite Transformations
// Implements the 4x4 homogeneous matrices by hand and applies them to the
// vertices of a wireframe cube (OpenGL only draws lines). Includes scaling
// about a fixed point and rotation about an arbitrary axis through two
// points. Keys 1-8 choose the transformation; the matrix is printed.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_3d_transformation_matrices.cpp -o cg_3d_transformation_matrices -lglut -lGLU -lGL && ./cg_3d_transformation_matrices
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>

// ------------------------- 4x4 matrix algebra (no OpenGL) -------------------------
struct Vec3 { double x, y, z; };
struct Mat4 { double m[4][4]; };

Mat4 identity() { Mat4 r{}; for (int i = 0; i < 4; i++) r.m[i][i] = 1; return r; }
Mat4 operator*(const Mat4 &a, const Mat4 &b) {
    Mat4 r{};
    for (int i = 0; i < 4; i++)
        for (int j = 0; j < 4; j++)
            for (int k = 0; k < 4; k++) r.m[i][j] += a.m[i][k] * b.m[k][j];
    return r;
}
Vec3 operator*(const Mat4 &a, Vec3 p) {
    double v[4] = {p.x, p.y, p.z, 1}, r[4] = {0, 0, 0, 0};
    for (int i = 0; i < 4; i++) for (int k = 0; k < 4; k++) r[i] += a.m[i][k] * v[k];
    return {r[0] / r[3], r[1] / r[3], r[2] / r[3]};
}
Mat4 translate(double tx, double ty, double tz) { Mat4 r = identity(); r.m[0][3] = tx; r.m[1][3] = ty; r.m[2][3] = tz; return r; }
Mat4 scale(double sx, double sy, double sz) { Mat4 r = identity(); r.m[0][0] = sx; r.m[1][1] = sy; r.m[2][2] = sz; return r; }
Mat4 rotateX(double deg) {
    double t = deg * M_PI / 180; Mat4 r = identity();
    r.m[1][1] = cos(t); r.m[1][2] = -sin(t); r.m[2][1] = sin(t); r.m[2][2] = cos(t); return r;
}
Mat4 rotateY(double deg) {
    double t = deg * M_PI / 180; Mat4 r = identity();
    r.m[0][0] = cos(t); r.m[0][2] = sin(t); r.m[2][0] = -sin(t); r.m[2][2] = cos(t); return r;
}
Mat4 rotateZ(double deg) {
    double t = deg * M_PI / 180; Mat4 r = identity();
    r.m[0][0] = cos(t); r.m[0][1] = -sin(t); r.m[1][0] = sin(t); r.m[1][1] = cos(t); return r;
}
Mat4 reflectXY() { return scale(1, 1, -1); }          // mirror in the xy plane: z -> -z
Mat4 shearZ(double a, double b) {                      // x' = x + a z, y' = y + b z
    Mat4 r = identity(); r.m[0][2] = a; r.m[1][2] = b; return r;
}
Mat4 scaleAbout(double s, Vec3 f) { return translate(f.x, f.y, f.z) * scale(s, s, s) * translate(-f.x, -f.y, -f.z); }

// Rotation about the axis through p1 and p2: translate p1 to the origin,
// align the axis with z (rotate about x then y), rotate about z, undo.
Mat4 rotateAboutAxis(Vec3 p1, Vec3 p2, double deg) {
    double a = p2.x - p1.x, b = p2.y - p1.y, c = p2.z - p1.z;
    double len = sqrt(a * a + b * b + c * c);
    a /= len; b /= len; c /= len;                       // unit direction (a, b, c)
    double d = sqrt(b * b + c * c);
    Mat4 Rx = identity(), Ry = identity();
    if (d > 1e-12) { Rx.m[1][1] = c / d; Rx.m[1][2] = -b / d; Rx.m[2][1] = b / d; Rx.m[2][2] = c / d; }
    Ry.m[0][0] = d; Ry.m[0][2] = -a; Ry.m[2][0] = a; Ry.m[2][2] = d;
    Mat4 RxInv = Rx, RyInv = Ry;                        // inverse of a rotation = transpose
    for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) { RxInv.m[i][j] = Rx.m[j][i]; RyInv.m[i][j] = Ry.m[j][i]; }
    return translate(p1.x, p1.y, p1.z) * RxInv * RyInv * rotateZ(deg) * Ry * Rx * translate(-p1.x, -p1.y, -p1.z);
}

void printMat(const char *name, const Mat4 &a) {
    printf("%s\n", name);
    for (int i = 0; i < 4; i++) printf("  [%7.3f %7.3f %7.3f %7.3f]\n", a.m[i][0], a.m[i][1], a.m[i][2], a.m[i][3]);
}
// ------------------------------ OpenGL display ------------------------------
Vec3 cubeV[8] = {{0, 0, 0}, {1, 0, 0}, {1, 1, 0}, {0, 1, 0}, {0, 0, 1}, {1, 0, 1}, {1, 1, 1}, {0, 1, 1}};
int edges[12][2] = {{0, 1}, {1, 2}, {2, 3}, {3, 0}, {4, 5}, {5, 6}, {6, 7}, {7, 4}, {0, 4}, {1, 5}, {2, 6}, {3, 7}};
Mat4 current = identity();
const char *currentName = "";

void choose(int k) {
    switch (k) {
    case 1: current = translate(1.5, 0.5, -1); currentName = "1: Translation T(1.5, 0.5, -1)"; break;
    case 2: current = scale(2, 0.5, 1.5); currentName = "2: Scaling S(2, 0.5, 1.5) about the origin"; break;
    case 3: current = rotateX(45); currentName = "3: Rotation about x axis by 45"; break;
    case 4: current = rotateY(60); currentName = "4: Rotation about y axis by 60"; break;
    case 5: current = rotateZ(30); currentName = "5: Rotation about z axis by 30"; break;
    case 6: current = reflectXY(); currentName = "6: Reflection about the xy plane"; break;
    case 7: current = shearZ(0.8, 0.4); currentName = "7: z-shear: x' = x + 0.8z, y' = y + 0.4z"; break;
    case 8: current = rotateAboutAxis({0, 0, 0}, {1, 1, 1}, 120); currentName = "8: Rotation by 120 about the axis (0,0,0)-(1,1,1)"; break;
    case 9: current = scaleAbout(1.8, {0.5, 0.5, 0.5}); currentName = "9: Scaling by 1.8 about the cube centre"; break;
    }
    printMat(currentName, current);
}

// Draws text at window pixel (x, y) regardless of the current 3D projection
void drawText(int x, int y, const char *s) {
    glMatrixMode(GL_PROJECTION);
    glPushMatrix();
    glLoadIdentity();
    gluOrtho2D(0, glutGet(GLUT_WINDOW_WIDTH), 0, glutGet(GLUT_WINDOW_HEIGHT));
    glMatrixMode(GL_MODELVIEW);
    glPushMatrix();
    glLoadIdentity();
    glRasterPos2i(x, y);
    while (*s) glutBitmapCharacter(GLUT_BITMAP_9_BY_15, *s++);
    glPopMatrix();
    glMatrixMode(GL_PROJECTION);
    glPopMatrix();
    glMatrixMode(GL_MODELVIEW);
}

void drawCube(const Mat4 &m) {
    glBegin(GL_LINES);
    for (auto &e : edges) {
        Vec3 a = m * cubeV[e[0]], b = m * cubeV[e[1]];
        glVertex3d(a.x, a.y, a.z);
        glVertex3d(b.x, b.y, b.z);
    }
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glMatrixMode(GL_MODELVIEW);
    glLoadIdentity();
    gluLookAt(5, 4, 6, 0.5, 0.5, 0.5, 0, 1, 0);
    glBegin(GL_LINES);
    glColor3f(0.6f, 0.2f, 0.2f); glVertex3f(-3, 0, 0); glVertex3f(3, 0, 0);
    glColor3f(0.2f, 0.6f, 0.2f); glVertex3f(0, -3, 0); glVertex3f(0, 3, 0);
    glColor3f(0.2f, 0.2f, 0.7f); glVertex3f(0, 0, -3); glVertex3f(0, 0, 3);
    glEnd();
    glColor3f(0.6f, 0.6f, 0.6f);
    drawCube(identity());
    glLineWidth(2);
    glColor3f(1, 1, 0);
    drawCube(current);
    glLineWidth(1);
    glColor3f(1, 1, 1);
    drawText(10, 10, currentName);
    glFlush();
}

void keyboard(unsigned char key, int, int) {
    if (key >= '1' && key <= '9') { choose(key - '0'); glutPostRedisplay(); }
    if (key == 27) exit(0);
}

int main(int argc, char **argv) {
    Vec3 p = rotateAboutAxis({0, 0, 0}, {1, 1, 1}, 120) * Vec3{1, 0, 0};
    printf("Check: rotating (1,0,0) by 120 degrees about (1,1,1) gives (%.3f, %.3f, %.3f), expected (0,1,0)\n", p.x, p.y, p.z);
    printf("Keys 1-9 select a transformation.\n");
    choose(4);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("3D transformation matrices (keys 1-9)");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluPerspective(40, 640.0 / 480, 0.5, 50);
    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutMainLoop();
    return 0;
}
