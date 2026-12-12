// Course: CSC214 Computer Graphics
// Unit 7 / Lab 8: Hidden Surface Removal in OpenGL (Depth Test and Back-Face Culling)
// OpenGL's own hidden surface removal: glEnable(GL_DEPTH_TEST) turns on the
// hardware z-buffer, glEnable(GL_CULL_FACE) + glCullFace(GL_BACK) discards
// back faces. Keys: d toggles the depth test, c toggles culling, f switches
// which faces are culled (back/front), space pauses.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_hidden_surface_opengl.cpp -o cg_hidden_surface_opengl -lglut -lGLU -lGL && ./cg_hidden_surface_opengl
#include <GL/glut.h>
#include <cstdio>
#include <cstdlib>

bool depthTest = true, culling = false, cullFront = false, paused = false;
float angle = 30;

void drawText(int x, int y, const char *s) {
    glMatrixMode(GL_PROJECTION); glPushMatrix(); glLoadIdentity(); gluOrtho2D(0, 640, 0, 480);
    glMatrixMode(GL_MODELVIEW); glPushMatrix(); glLoadIdentity();
    glDisable(GL_DEPTH_TEST);
    glColor3f(1, 1, 1);
    glRasterPos2i(x, y);
    while (*s) glutBitmapCharacter(GLUT_BITMAP_9_BY_15, *s++);
    glPopMatrix(); glMatrixMode(GL_PROJECTION); glPopMatrix(); glMatrixMode(GL_MODELVIEW);
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    if (depthTest) glEnable(GL_DEPTH_TEST); else glDisable(GL_DEPTH_TEST);
    if (culling) glEnable(GL_CULL_FACE); else glDisable(GL_CULL_FACE);
    glCullFace(cullFront ? GL_FRONT : GL_BACK);
    glFrontFace(GL_CCW);                         // counter-clockwise = front face

    glLoadIdentity();
    gluLookAt(0, 3, 8, 0, 0, 0, 0, 1, 0);
    glRotatef(angle, 0, 1, 0);

    glPushMatrix();                              // a solid torus and a teapot that intersect
    glColor3f(0.2f, 0.7f, 1);
    glRotatef(70, 1, 0, 0);
    glutSolidTorus(0.5, 1.8, 20, 40);
    glPopMatrix();
    glColor3f(1, 0.6f, 0.2f);
    glFrontFace(GL_CW);                          // GLUT's teapot is wound clockwise
    glutSolidTeapot(1.0);
    glFrontFace(GL_CCW);

    // a cube made of differently coloured faces
    glPushMatrix();
    glTranslatef(0, -1.8f, 0);
    glScalef(3, 0.3f, 3);
    glColor3f(0.4f, 0.8f, 0.3f);
    glutSolidCube(1);
    glPopMatrix();

    char buf[128];
    snprintf(buf, sizeof buf, "depth test: %s   culling: %s (%s faces)", depthTest ? "ON" : "OFF",
             culling ? "ON" : "OFF", cullFront ? "front" : "back");
    drawText(10, 10, buf);
    glutSwapBuffers();
}

void timer(int) { if (!paused) { angle += 1; glutPostRedisplay(); } glutTimerFunc(30, timer, 0); }
void keyboard(unsigned char k, int, int) {
    if (k == 'd') depthTest = !depthTest;
    if (k == 'c') culling = !culling;
    if (k == 'f') cullFront = !cullFront;
    if (k == ' ') paused = !paused;
    if (k == 27) exit(0);
    glutPostRedisplay();
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);   // request a depth buffer
    glutInitWindowSize(640, 480);
    glutCreateWindow("Hidden surface removal in OpenGL");
    glClearColor(0.1f, 0.1f, 0.15f, 1);
    glEnable(GL_LIGHTING);                       // simple lighting so surfaces have shape
    glEnable(GL_LIGHT0);
    glEnable(GL_COLOR_MATERIAL);
    glEnable(GL_NORMALIZE);
    glMatrixMode(GL_PROJECTION);
    gluPerspective(45, 640.0 / 480, 1, 50);
    glMatrixMode(GL_MODELVIEW);
    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutTimerFunc(30, timer, 0);
    printf("d: depth test, c: culling, f: cull front/back, space: pause\n");
    glutMainLoop();
    return 0;
}
