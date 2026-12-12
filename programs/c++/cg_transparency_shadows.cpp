// Course: CSC214 Computer Graphics
// Unit 8.2: Transparency and Shadows
// Transparency with alpha blending: C = alpha * Csource + (1 - alpha) * Cdest
// (glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA)); opaque objects are
// drawn first, then transparent ones with depth writes off. Shadows are
// planar projections of the objects onto the floor from the light position
// using a shadow matrix. Keys: + / - change the glass opacity, space pauses.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_transparency_shadows.cpp -o cg_transparency_shadows -lglut -lGLU -lGL && ./cg_transparency_shadows
#include <GL/glut.h>
#include <cstdio>
#include <cstdlib>

float alpha = 0.4f, spin = 0;
bool paused = false;
float light[4] = {3, 6, 2, 1};

// Projects geometry onto the plane ax + by + cz + d = 0 from a point light
void shadowMatrix(float m[16], const float plane[4], const float lp[4]) {
    float dot = plane[0] * lp[0] + plane[1] * lp[1] + plane[2] * lp[2] + plane[3] * lp[3];
    for (int col = 0; col < 4; col++)
        for (int row = 0; row < 4; row++)
            m[col * 4 + row] = (row == col ? dot : 0) - lp[row] * plane[col];   // column-major
}

void objects(bool shadowPass) {
    glPushMatrix();
    glTranslatef(-1.2f, 0, 0);
    glRotatef(spin, 0, 1, 0);
    if (!shadowPass) glColor3f(0.9f, 0.4f, 0.2f);
    glutSolidTeapot(0.8);
    glPopMatrix();
    glPushMatrix();
    glTranslatef(1.5f, 0, 0.5f);
    glRotatef(spin * 2, 1, 1, 0);
    if (!shadowPass) glColor3f(0.2f, 0.7f, 0.9f);
    glutSolidTorus(0.25, 0.6, 16, 32);
    glPopMatrix();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glLoadIdentity();
    gluLookAt(0, 3, 7, 0, 0, 0, 0, 1, 0);
    glLightfv(GL_LIGHT0, GL_POSITION, light);

    glColor3f(0.5f, 0.6f, 0.5f);                     // floor at y = -1
    glBegin(GL_QUADS);
    glNormal3f(0, 1, 0);
    glVertex3f(-5, -1, -4); glVertex3f(-5, -1, 4); glVertex3f(5, -1, 4); glVertex3f(5, -1, -4);
    glEnd();

    float plane[4] = {0, 1, 0, 0.99f}, m[16];         // just above the floor: y + 0.99 = 0
    shadowMatrix(m, plane, light);
    glDisable(GL_LIGHTING);
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    glColor4f(0, 0, 0, 0.5f);                         // semi-transparent black shadow
    glPushMatrix();
    glMultMatrixf(m);
    objects(true);
    glPopMatrix();
    glEnable(GL_LIGHTING);

    glDisable(GL_BLEND);
    objects(false);                                   // opaque objects

    glEnable(GL_BLEND);                               // transparent glass pane last
    glDepthMask(GL_FALSE);
    glColor4f(0.6f, 0.8f, 1, alpha);
    glBegin(GL_QUADS);
    glNormal3f(0, 0, 1);
    glVertex3f(-2.5f, -1, 1.8f); glVertex3f(2.5f, -1, 1.8f); glVertex3f(2.5f, 1.5f, 1.8f); glVertex3f(-2.5f, 1.5f, 1.8f);
    glEnd();
    glDepthMask(GL_TRUE);
    glDisable(GL_BLEND);

    glDisable(GL_LIGHTING);
    glColor3f(1, 1, 0);
    glPushMatrix();
    glTranslatef(light[0], light[1], light[2]);
    glutSolidSphere(0.1, 8, 8);
    glPopMatrix();
    glEnable(GL_LIGHTING);
    glutSwapBuffers();
}

void keyboard(unsigned char k, int, int) {
    if (k == '+' && alpha < 1) alpha += 0.1f;
    if (k == '-' && alpha > 0) alpha -= 0.1f;
    if (k == ' ') paused = !paused;
    if (k == 27) exit(0);
    printf("glass alpha = %.1f\n", alpha);
    glutPostRedisplay();
}

void timer(int) { if (!paused) { spin += 1; glutPostRedisplay(); } glutTimerFunc(30, timer, 0); }

int main(int argc, char **argv) {
    float plane[4] = {0, 1, 0, 1}, m[16];
    shadowMatrix(m, plane, light);
    // project the point (0, 1, 0): shadow should lie on y = -1
    float p[4] = {0, 1, 0, 1}, r[4] = {0, 0, 0, 0};
    for (int row = 0; row < 4; row++) for (int col = 0; col < 4; col++) r[row] += m[col * 4 + row] * p[col];
    printf("Shadow of (0, 1, 0) from light (3, 6, 2) on y = -1: (%.3f, %.3f, %.3f)\n", r[0] / r[3], r[1] / r[3], r[2] / r[3]);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Transparency (alpha blending) and planar shadows");
    glClearColor(0.1f, 0.1f, 0.15f, 1);
    glEnable(GL_DEPTH_TEST);
    glEnable(GL_LIGHTING);
    glEnable(GL_LIGHT0);
    glEnable(GL_COLOR_MATERIAL);
    glEnable(GL_NORMALIZE);
    glMatrixMode(GL_PROJECTION);
    gluPerspective(45, 640.0 / 480, 1, 50);
    glMatrixMode(GL_MODELVIEW);
    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutTimerFunc(30, timer, 0);
    glutMainLoop();
    return 0;
}
