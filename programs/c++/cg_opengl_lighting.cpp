// Course: CSC214 Computer Graphics
// Unit 10 / Unit 8: Viewing and Lighting in OpenGL
// Sets up a positional light (ambient, diffuse, specular components and
// attenuation) and materials (ambient/diffuse/specular/shininess) for a
// row of spheres. Keys: s toggles GL_SMOOTH / GL_FLAT shading, 1/2/3 toggle
// ambient/diffuse/specular light, a toggles attenuation, arrows move the
// light (drawn as a small yellow cube), space pauses.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_opengl_lighting.cpp -o cg_opengl_lighting -lglut -lGLU -lGL && ./cg_opengl_lighting
#include <GL/glut.h>
#include <cstdio>
#include <cstdlib>

bool smooth = true, useAmbient = true, useDiffuse = true, useSpecular = true, attenuate = false, paused = false;
float lightPos[4] = {2, 3, 4, 1};          // w = 1: positional light
float spin = 0;

void setLight() {
    float ambient[4] = {0.2f, 0.2f, 0.2f, 1}, diffuse[4] = {0.9f, 0.9f, 0.9f, 1}, specular[4] = {1, 1, 1, 1}, off[4] = {0, 0, 0, 1};
    glLightfv(GL_LIGHT0, GL_AMBIENT, useAmbient ? ambient : off);
    glLightfv(GL_LIGHT0, GL_DIFFUSE, useDiffuse ? diffuse : off);
    glLightfv(GL_LIGHT0, GL_SPECULAR, useSpecular ? specular : off);
    glLightf(GL_LIGHT0, GL_CONSTANT_ATTENUATION, 1);
    glLightf(GL_LIGHT0, GL_LINEAR_ATTENUATION, attenuate ? 0.15f : 0);
    glLightf(GL_LIGHT0, GL_QUADRATIC_ATTENUATION, attenuate ? 0.03f : 0);
    glShadeModel(smooth ? GL_SMOOTH : GL_FLAT);
}

void material(float r, float g, float b, float shininess) {
    float amb[4] = {r * 0.3f, g * 0.3f, b * 0.3f, 1}, dif[4] = {r, g, b, 1}, spec[4] = {0.8f, 0.8f, 0.8f, 1};
    glMaterialfv(GL_FRONT, GL_AMBIENT, amb);
    glMaterialfv(GL_FRONT, GL_DIFFUSE, dif);
    glMaterialfv(GL_FRONT, GL_SPECULAR, spec);
    glMaterialf(GL_FRONT, GL_SHININESS, shininess);   // 0 (dull) .. 128 (shiny)
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glLoadIdentity();
    gluLookAt(0, 2, 9, 0, 0, 0, 0, 1, 0);
    setLight();
    glLightfv(GL_LIGHT0, GL_POSITION, lightPos);      // transformed by the current modelview

    float shin[3] = {5, 30, 120};
    float col[3][3] = {{0.9f, 0.2f, 0.2f}, {0.2f, 0.8f, 0.3f}, {0.3f, 0.4f, 1}};
    for (int i = 0; i < 3; i++) {
        glPushMatrix();
        glTranslatef(-2.6f + 2.6f * i, 0.4f, 0);
        glRotatef(spin, 0, 1, 0);
        material(col[i][0], col[i][1], col[i][2], shin[i]);
        glutSolidSphere(1.0, 16, 12);                 // coarse mesh makes flat shading visible
        glPopMatrix();
    }
    glPushMatrix();                                   // floor
    glTranslatef(0, -1, 0);
    glScalef(10, 0.1f, 4);
    material(0.6f, 0.6f, 0.6f, 10);
    glutSolidCube(1);
    glPopMatrix();

    glDisable(GL_LIGHTING);                           // show where the light is
    glColor3f(1, 1, 0);
    glPushMatrix();
    glTranslatef(lightPos[0], lightPos[1], lightPos[2]);
    glutSolidCube(0.2);
    glPopMatrix();
    glEnable(GL_LIGHTING);
    glutSwapBuffers();
}

void keyboard(unsigned char k, int, int) {
    if (k == 's') smooth = !smooth;
    if (k == '1') useAmbient = !useAmbient;
    if (k == '2') useDiffuse = !useDiffuse;
    if (k == '3') useSpecular = !useSpecular;
    if (k == 'a') attenuate = !attenuate;
    if (k == ' ') paused = !paused;
    if (k == 27) exit(0);
    printf("shading %s | ambient %d diffuse %d specular %d | attenuation %d\n", smooth ? "SMOOTH" : "FLAT",
           useAmbient, useDiffuse, useSpecular, attenuate);
    glutPostRedisplay();
}

void special(int key, int, int) {
    if (key == GLUT_KEY_LEFT) lightPos[0] -= 0.5f;
    if (key == GLUT_KEY_RIGHT) lightPos[0] += 0.5f;
    if (key == GLUT_KEY_UP) lightPos[1] += 0.5f;
    if (key == GLUT_KEY_DOWN) lightPos[1] -= 0.5f;
    glutPostRedisplay();
}

void timer(int) { if (!paused) { spin += 1; glutPostRedisplay(); } glutTimerFunc(30, timer, 0); }

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);
    glutInitWindowSize(640, 480);
    glutCreateWindow("OpenGL lighting and materials (shininess 5, 30, 120)");
    glClearColor(0.05f, 0.05f, 0.1f, 1);
    glEnable(GL_DEPTH_TEST);
    glEnable(GL_LIGHTING);
    glEnable(GL_LIGHT0);
    glEnable(GL_NORMALIZE);
    glMatrixMode(GL_PROJECTION);
    gluPerspective(45, 640.0 / 480, 1, 50);
    glMatrixMode(GL_MODELVIEW);
    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutSpecialFunc(special);
    glutTimerFunc(30, timer, 0);
    printf("s: smooth/flat, 1 2 3: ambient/diffuse/specular, a: attenuation, arrows: move light\n");
    glutMainLoop();
    return 0;
}
