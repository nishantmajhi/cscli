// Course: CSC214 Computer Graphics
// Unit 3.4: Clipping - Point Clipping
// A point (x, y) is kept only if xwmin <= x <= xwmax and ywmin <= y <= ywmax.
// Random points are generated; those inside the clip window are drawn
// green, the clipped ones dim red.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_point_clipping.cpp -o cg_point_clipping -lglut -lGLU -lGL && ./cg_point_clipping
#include <GL/glut.h>
#include <cstdio>
#include <cstdlib>
#include <vector>

// ------------------------ Point clipping (no OpenGL) ------------------------
struct Point { int x, y; };
struct Window { int xmin, ymin, xmax, ymax; };

bool clipPoint(Point p, Window w) {
    return p.x >= w.xmin && p.x <= w.xmax && p.y >= w.ymin && p.y <= w.ymax;
}
// ------------------------------ OpenGL display ------------------------------
Window clipWin = {160, 120, 480, 360};
std::vector<Point> pts;

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(1, 1, 0);
    glBegin(GL_LINE_LOOP);
    glVertex2i(clipWin.xmin, clipWin.ymin); glVertex2i(clipWin.xmax, clipWin.ymin);
    glVertex2i(clipWin.xmax, clipWin.ymax); glVertex2i(clipWin.xmin, clipWin.ymax);
    glEnd();
    glPointSize(4);
    glBegin(GL_POINTS);
    for (Point p : pts) {
        if (clipPoint(p, clipWin)) glColor3f(0.2f, 1, 0.3f);
        else glColor3f(0.4f, 0.1f, 0.1f);
        glVertex2i(p.x, p.y);
    }
    glEnd();
    glFlush();
}

int main(int argc, char **argv) {
    srand(7);
    int inside = 0;
    for (int i = 0; i < 300; i++) {
        Point p = {rand() % 640, rand() % 480};
        pts.push_back(p);
        if (clipPoint(p, clipWin)) inside++;
    }
    printf("Clip window (%d,%d)-(%d,%d): %d of %zu points visible\n",
           clipWin.xmin, clipWin.ymin, clipWin.xmax, clipWin.ymax, inside, pts.size());
    Point tests[] = {{200, 200}, {100, 200}, {480, 360}, {500, 100}};
    for (Point p : tests) printf("  (%d, %d) -> %s\n", p.x, p.y, clipPoint(p, clipWin) ? "accepted" : "rejected");

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Point clipping");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
