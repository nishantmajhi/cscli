// Course: CSC214 Computer Graphics
// Unit 10: Introduction to OpenGL - Callback Functions (display, reshape,
//          keyboard, special keys, mouse, motion, idle) and a popup menu
// Left click adds a point, the right button opens a colour menu. Keys:
// c = clear, p/l/g = draw as points / line strip / polygon, arrow keys move
// all points, Esc = quit.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_callbacks_input.cpp -o cg_callbacks_input -lglut -lGLU -lGL && ./cg_callbacks_input
#include <GL/glut.h>
#include <cstdio>
#include <cstdlib>
#include <vector>

struct P { int x, y; };
std::vector<P> pts;
GLenum mode = GL_LINE_STRIP;
float color[3] = {1, 1, 0};
int winW = 640, winH = 480, mouseX = 0, mouseY = 0;

void display() {                                   // called whenever a redraw is needed
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3fv(color);
    glPointSize(5);
    glBegin(mode);
    for (const P &p : pts) glVertex2i(p.x, p.y);
    glEnd();
    char buf[64];
    snprintf(buf, sizeof buf, "points: %zu  mouse: (%d, %d)", pts.size(), mouseX, mouseY);
    glColor3f(1, 1, 1);
    glRasterPos2i(10, 10);
    for (char *c = buf; *c; c++) glutBitmapCharacter(GLUT_BITMAP_9_BY_15, *c);
    glutSwapBuffers();
}

void reshape(int w, int h) {                       // window resized
    winW = w;
    winH = h;
    glViewport(0, 0, w, h);
    glMatrixMode(GL_PROJECTION);
    glLoadIdentity();
    gluOrtho2D(0, w, 0, h);                        // keep 1 unit = 1 pixel
    glMatrixMode(GL_MODELVIEW);
}

void mouse(int button, int state, int x, int y) {
    if (button == GLUT_LEFT_BUTTON && state == GLUT_DOWN) {
        pts.push_back({x, winH - y});              // GLUT y runs downward: flip it
        printf("Added point (%d, %d)\n", x, winH - y);
        glutPostRedisplay();
    }
}

void passiveMotion(int x, int y) {                 // mouse moved with no button pressed
    mouseX = x;
    mouseY = winH - y;
    glutPostRedisplay();
}

void keyboard(unsigned char key, int, int) {
    switch (key) {
    case 'c': pts.clear(); break;
    case 'p': mode = GL_POINTS; break;
    case 'l': mode = GL_LINE_STRIP; break;
    case 'g': mode = GL_POLYGON; break;
    case 27: exit(0);                              // Esc
    }
    glutPostRedisplay();
}

void special(int key, int, int) {                  // arrow keys
    int dx = 0, dy = 0;
    if (key == GLUT_KEY_LEFT) dx = -10;
    if (key == GLUT_KEY_RIGHT) dx = 10;
    if (key == GLUT_KEY_UP) dy = 10;
    if (key == GLUT_KEY_DOWN) dy = -10;
    for (P &p : pts) { p.x += dx; p.y += dy; }
    glutPostRedisplay();
}

void menu(int choice) {                            // popup menu on the right button
    float colors[3][3] = {{1, 0, 0}, {0, 1, 0}, {1, 1, 0}};
    for (int i = 0; i < 3; i++) color[i] = colors[choice][i];
    glutPostRedisplay();
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB);
    glutInitWindowSize(winW, winH);
    glutCreateWindow("Callbacks: click to add points, right-click for colours");
    glClearColor(0, 0, 0, 1);
    pts = {{100, 100}, {200, 300}, {300, 150}};    // a few starting points
    glutDisplayFunc(display);
    glutReshapeFunc(reshape);
    glutMouseFunc(mouse);
    glutPassiveMotionFunc(passiveMotion);
    glutKeyboardFunc(keyboard);
    glutSpecialFunc(special);
    glutCreateMenu(menu);
    glutAddMenuEntry("Red", 0);
    glutAddMenuEntry("Green", 1);
    glutAddMenuEntry("Yellow", 2);
    glutAttachMenu(GLUT_RIGHT_BUTTON);
    printf("Left click: add point | right click: colour menu | c p l g | arrows | Esc\n");
    glutMainLoop();
    return 0;
}
