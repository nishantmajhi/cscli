// Course: CSC214 Computer Graphics
// Unit 4.1 / Lab 6: Simple 3D Object with Basic Transformations (Translation, Rotation, Scaling)
// A colour cube transformed with glTranslatef, glRotatef and glScalef,
// using the depth buffer for hidden surfaces and double buffering.
// Keys: arrows / PgUp PgDn translate (x, y, z), x y z rotate about each
// axis (X Y Z reverse), + - scale, a toggles auto-rotation, r resets.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_3d_transformations.cpp -o cg_3d_transformations -lglut -lGLU -lGL && ./cg_3d_transformations
#include <GL/glut.h>
#include <cstdio>
#include <cstdlib>

float tx = 0, ty = 0, tz = 0;        // translation
float rx = 25, ry = -35, rz = 0;     // rotation angles in degrees
float s = 1;                         // uniform scale factor
bool autoRotate = false;

void cube() {
    // 6 faces, each a different colour; vertices in counter-clockwise order
    static const float v[8][3] = {{-1, -1, -1}, {1, -1, -1}, {1, 1, -1}, {-1, 1, -1},
                                  {-1, -1, 1},  {1, -1, 1},  {1, 1, 1},  {-1, 1, 1}};
    static const int f[6][4] = {{4, 5, 6, 7}, {1, 0, 3, 2}, {5, 1, 2, 6}, {0, 4, 7, 3}, {7, 6, 2, 3}, {0, 1, 5, 4}};
    static const float c[6][3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}, {1, 1, 0}, {1, 0, 1}, {0, 1, 1}};
    glBegin(GL_QUADS);
    for (int i = 0; i < 6; i++) {
        glColor3fv(c[i]);
        for (int k = 0; k < 4; k++) glVertex3fv(v[f[i][k]]);
    }
    glEnd();
    glColor3f(0, 0, 0);                         // black edges
    glLineWidth(2);
    for (int i = 0; i < 6; i++) {
        glBegin(GL_LINE_LOOP);
        for (int k = 0; k < 4; k++) glVertex3f(v[f[i][k]][0] * 1.001f, v[f[i][k]][1] * 1.001f, v[f[i][k]][2] * 1.001f);
        glEnd();
    }
}

void axes() {
    glLineWidth(1);
    glBegin(GL_LINES);
    glColor3f(1, 0.3f, 0.3f); glVertex3f(0, 0, 0); glVertex3f(3, 0, 0);   // x red
    glColor3f(0.3f, 1, 0.3f); glVertex3f(0, 0, 0); glVertex3f(0, 3, 0);   // y green
    glColor3f(0.3f, 0.3f, 1); glVertex3f(0, 0, 0); glVertex3f(0, 0, 3);   // z blue
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glMatrixMode(GL_MODELVIEW);
    glLoadIdentity();
    gluLookAt(0, 0, 10, 0, 0, 0, 0, 1, 0);      // camera on the +z axis
    glRotatef(20, 1, 0, 0);                     // fixed view tilt so axes are visible
    glRotatef(-30, 0, 1, 0);
    axes();
    // Transformations are applied to the object in reverse order of the calls:
    // scale first, then rotate, then translate.
    glTranslatef(tx, ty, tz);
    glRotatef(rx, 1, 0, 0);
    glRotatef(ry, 0, 1, 0);
    glRotatef(rz, 0, 0, 1);
    glScalef(s, s, s);
    cube();
    glutSwapBuffers();
}

void reshape(int w, int h) {
    glViewport(0, 0, w, h);
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    gluPerspective(45, (double)w / (h ? h : 1), 1, 100);
}

void keyboard(unsigned char key, int, int) {
    switch (key) {
    case 'x': rx += 10; break;  case 'X': rx -= 10; break;
    case 'y': ry += 10; break;  case 'Y': ry -= 10; break;
    case 'z': rz += 10; break;  case 'Z': rz -= 10; break;
    case '+': s *= 1.1f; break; case '-': s /= 1.1f; break;
    case 'a': autoRotate = !autoRotate; break;
    case 'r': tx = ty = tz = rz = 0; rx = 25; ry = -35; s = 1; break;
    case 27: exit(0);
    }
    printf("T = (%.1f, %.1f, %.1f)  R = (%.0f, %.0f, %.0f)  S = %.2f\n", tx, ty, tz, rx, ry, rz, s);
    glutPostRedisplay();
}

void special(int key, int, int) {
    if (key == GLUT_KEY_LEFT) tx -= 0.5f;
    if (key == GLUT_KEY_RIGHT) tx += 0.5f;
    if (key == GLUT_KEY_UP) ty += 0.5f;
    if (key == GLUT_KEY_DOWN) ty -= 0.5f;
    if (key == GLUT_KEY_PAGE_UP) tz += 0.5f;
    if (key == GLUT_KEY_PAGE_DOWN) tz -= 0.5f;
    glutPostRedisplay();
}

void timer(int) {
    if (autoRotate) { ry += 2; glutPostRedisplay(); }
    glutTimerFunc(30, timer, 0);
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);
    glutInitWindowSize(640, 480);
    glutCreateWindow("3D transformations: translate, rotate, scale");
    glClearColor(0.15f, 0.15f, 0.2f, 1);
    glEnable(GL_DEPTH_TEST);
    glutDisplayFunc(display);
    glutReshapeFunc(reshape);
    glutKeyboardFunc(keyboard);
    glutSpecialFunc(special);
    glutTimerFunc(30, timer, 0);
    printf("Keys: arrows/PgUp/PgDn translate, x y z (X Y Z) rotate, + - scale, a auto-rotate, r reset\n");
    glutMainLoop();
    return 0;
}
