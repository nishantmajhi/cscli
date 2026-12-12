// Course: CSC214 Computer Graphics
// Unit 10: Introduction to OpenGL - Basic Drawing Primitives and Colour Commands
// Draws every OpenGL primitive type (points, lines, line strip, line loop,
// triangles, triangle strip/fan, quads, polygon) with glColor3f, point
// size, line width and line stipple.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_basic_primitives.cpp -o cg_basic_primitives -lglut -lGLU -lGL && ./cg_basic_primitives
#include <GL/glut.h>

void label(float x, float y, const char *s) {
    glColor3f(1, 1, 1);
    glRasterPos2f(x, y);
    while (*s) glutBitmapCharacter(GLUT_BITMAP_HELVETICA_10, *s++);
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);

    // Row 1 (y 330..450)
    glPointSize(6);
    glColor3f(1, 0, 0);
    glBegin(GL_POINTS);
    glVertex2f(30, 420); glVertex2f(70, 440); glVertex2f(110, 400); glVertex2f(60, 360);
    glEnd();
    label(30, 335, "GL_POINTS");

    glLineWidth(3);
    glColor3f(0, 1, 0);
    glBegin(GL_LINES);                       // pairs of vertices
    glVertex2f(170, 360); glVertex2f(260, 440);
    glVertex2f(170, 440); glVertex2f(260, 360);
    glEnd();
    label(175, 335, "GL_LINES");

    glColor3f(0, 0.6f, 1);
    glBegin(GL_LINE_STRIP);                  // connected, open
    glVertex2f(320, 360); glVertex2f(350, 440); glVertex2f(380, 360); glVertex2f(410, 440);
    glEnd();
    label(320, 335, "GL_LINE_STRIP");

    glEnable(GL_LINE_STIPPLE);
    glLineStipple(1, 0x00FF);                // dashed pattern
    glColor3f(1, 1, 0);
    glBegin(GL_LINE_LOOP);                   // connected, closed
    glVertex2f(470, 360); glVertex2f(600, 360); glVertex2f(600, 440); glVertex2f(470, 440);
    glEnd();
    glDisable(GL_LINE_STIPPLE);
    label(470, 335, "GL_LINE_LOOP (stippled)");

    // Row 2 (y 180..300)
    glBegin(GL_TRIANGLES);                   // per-vertex colours are interpolated
    glColor3f(1, 0, 0); glVertex2f(30, 190);
    glColor3f(0, 1, 0); glVertex2f(130, 190);
    glColor3f(0, 0, 1); glVertex2f(80, 290);
    glEnd();
    label(30, 170, "GL_TRIANGLES");

    glColor3f(0.9f, 0.5f, 0.1f);
    glBegin(GL_TRIANGLE_STRIP);
    glVertex2f(170, 190); glVertex2f(190, 290); glVertex2f(220, 190);
    glVertex2f(240, 290); glVertex2f(270, 190);
    glEnd();
    label(170, 170, "GL_TRIANGLE_STRIP");

    glBegin(GL_TRIANGLE_FAN);
    glColor3f(1, 1, 1); glVertex2f(370, 200);     // centre of the fan
    glColor3f(1, 0, 1); glVertex2f(430, 200);
    glColor3f(0, 1, 1); glVertex2f(420, 260);
    glColor3f(1, 1, 0); glVertex2f(370, 290);
    glColor3f(0, 1, 0); glVertex2f(320, 260);
    glEnd();
    label(320, 170, "GL_TRIANGLE_FAN");

    glColor3f(0.5f, 0.3f, 0.9f);
    glBegin(GL_QUADS);
    glVertex2f(480, 190); glVertex2f(600, 190); glVertex2f(600, 290); glVertex2f(480, 290);
    glEnd();
    label(480, 170, "GL_QUADS");

    // Row 3: polygon and a filled/outlined pair
    glColor3f(0.2f, 0.8f, 0.4f);
    glBegin(GL_POLYGON);                     // convex polygon (hexagon)
    glVertex2f(60, 40); glVertex2f(120, 40); glVertex2f(150, 90);
    glVertex2f(120, 140); glVertex2f(60, 140); glVertex2f(30, 90);
    glEnd();
    label(50, 20, "GL_POLYGON");

    glPolygonMode(GL_FRONT_AND_BACK, GL_LINE); // outline mode for polygons
    glLineWidth(1);
    glColor3f(1, 0.4f, 0.4f);
    glBegin(GL_POLYGON);
    glVertex2f(220, 40); glVertex2f(320, 40); glVertex2f(340, 120); glVertex2f(200, 120);
    glEnd();
    glPolygonMode(GL_FRONT_AND_BACK, GL_FILL);
    label(200, 20, "glPolygonMode(GL_LINE)");

    glRectf(420, 40, 560, 140);              // shortcut for an axis-aligned rectangle
    label(420, 20, "glRectf");
    glFlush();
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("OpenGL drawing primitives");
    glClearColor(0.1f, 0.1f, 0.15f, 1);      // background colour
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);              // 1 unit = 1 pixel, origin bottom-left
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
