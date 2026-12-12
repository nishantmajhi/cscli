// Course: CSC214 Computer Graphics
// Unit 4.3 / Unit 10: Three-Dimensional Viewing Pipeline in OpenGL
// Modelling -> viewing (gluLookAt: eye, look-at point, up vector) ->
// projection (glOrtho for parallel, glFrustum / gluPerspective for
// perspective) -> viewport. A row of cubes shows how parallel projection
// keeps sizes while perspective makes distant objects smaller.
// Keys: p toggles projection, arrows orbit the camera, w/s move closer/farther.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_3d_viewing_opengl.cpp -o cg_3d_viewing_opengl -lglut -lGLU -lGL && ./cg_3d_viewing_opengl
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>

bool perspectiveMode = true;
double camAngle = 30, camHeight = 4, camDist = 12;
int winW = 640, winH = 480;

void setProjection() {
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    double aspect = (double)winW / winH;
    if (perspectiveMode)
        gluPerspective(45, aspect, 1, 100);                 // fovy, aspect, near, far
    else
        glOrtho(-8 * aspect, 8 * aspect, -8, 8, 1, 100);    // left, right, bottom, top, near, far
    glMatrixMode(GL_MODELVIEW);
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

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    setProjection();
    glLoadIdentity();
    double a = camAngle * M_PI / 180;
    gluLookAt(camDist * sin(a), camHeight, camDist * cos(a),   // eye (viewing reference point)
              0, 0, 0,                                         // look-at point
              0, 1, 0);                                        // view-up vector

    glColor3f(0.3f, 0.3f, 0.3f);                               // ground grid
    glBegin(GL_LINES);
    for (int i = -10; i <= 10; i++) {
        glVertex3f(i, -1, -10); glVertex3f(i, -1, 10);
        glVertex3f(-10, -1, i); glVertex3f(10, -1, i);
    }
    glEnd();

    for (int k = 0; k < 5; k++) {                              // equal cubes going into the distance
        glPushMatrix();
        glTranslatef(-2.0f + k * 1.0f, 0, 4.0f - k * 3.5f);
        glColor3f(0.2f + 0.2f * k, 0.8f - 0.15f * k, 1 - 0.2f * k);
        glutSolidCube(1.6);
        glColor3f(0, 0, 0);
        glutWireCube(1.61);
        glPopMatrix();
    }
    glColor3f(1, 1, 1);
    drawText(10, 10, perspectiveMode ? "gluPerspective (p to toggle)" : "glOrtho (p to toggle)");
    glutSwapBuffers();
}

void reshape(int w, int h) { winW = w; winH = h ? h : 1; glViewport(0, 0, w, winH); }

void keyboard(unsigned char key, int, int) {
    if (key == 'p') perspectiveMode = !perspectiveMode;
    if (key == 'w' && camDist > 4) camDist -= 1;
    if (key == 's') camDist += 1;
    if (key == 27) exit(0);
    glutPostRedisplay();
}

void special(int key, int, int) {
    if (key == GLUT_KEY_LEFT) camAngle -= 5;
    if (key == GLUT_KEY_RIGHT) camAngle += 5;
    if (key == GLUT_KEY_UP) camHeight += 0.5;
    if (key == GLUT_KEY_DOWN) camHeight -= 0.5;
    glutPostRedisplay();
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);
    glutInitWindowSize(winW, winH);
    glutCreateWindow("3D viewing pipeline: gluLookAt + projection");
    glClearColor(0.1f, 0.1f, 0.15f, 1);
    glEnable(GL_DEPTH_TEST);
    glutDisplayFunc(display);
    glutReshapeFunc(reshape);
    glutKeyboardFunc(keyboard);
    glutSpecialFunc(special);
    printf("p: parallel/perspective, arrows: orbit camera, w/s: zoom, Esc: quit\n");
    glutMainLoop();
    return 0;
}
