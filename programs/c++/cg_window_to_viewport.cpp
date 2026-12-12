// Course: CSC214 Computer Graphics
// Unit 3.3: Two-Dimensional Viewing - Window to Viewport Coordinate Transformation
// A scene in world coordinates is seen through a window (xwmin..xwmax,
// ywmin..ywmax) and mapped to a viewport with
//   xv = xvmin + (xw - xwmin) * sx,  sx = (xvmax - xvmin) / (xwmax - xwmin)
// (same for y). The left half shows the world with the window, the right
// half the viewport. Arrow keys pan the window, +/- zoom it.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_window_to_viewport.cpp -o cg_window_to_viewport -lglut -lGLU -lGL && ./cg_window_to_viewport
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <vector>

// ------------------ Window-to-viewport mapping (no OpenGL) ------------------
struct Point { double x, y; };
struct Rect { double xmin, ymin, xmax, ymax; };

Point windowToViewport(Point w, Rect win, Rect vp) {
    double sx = (vp.xmax - vp.xmin) / (win.xmax - win.xmin);
    double sy = (vp.ymax - vp.ymin) / (win.ymax - win.ymin);
    return {vp.xmin + (w.x - win.xmin) * sx, vp.ymin + (w.y - win.ymin) * sy};
}
// ------------------------------ OpenGL display ------------------------------
std::vector<std::vector<Point>> scene;                 // world-coordinate polylines
Rect win = {60, 60, 200, 160};                         // window in world coordinates
Rect vp = {340, 60, 620, 360};                         // viewport in screen pixels

void buildScene() {
    std::vector<Point> house = {{40, 40}, {160, 40}, {160, 120}, {100, 180}, {40, 120}, {40, 40}};
    std::vector<Point> circle;
    for (int i = 0; i <= 36; i++) circle.push_back({220 + 40 * cos(i * M_PI / 18), 160 + 40 * sin(i * M_PI / 18)});
    std::vector<Point> zigzag;
    for (int i = 0; i <= 10; i++) zigzag.push_back({20 + i * 25.0, (i % 2) ? 230.0 : 200.0});
    scene = {house, circle, zigzag};
}

void drawPolyline(const std::vector<Point> &pl) {
    glBegin(GL_LINE_STRIP);
    for (Point p : pl) glVertex2d(p.x, p.y);
    glEnd();
}

void rectOutline(Rect r) {
    glBegin(GL_LINE_LOOP);
    glVertex2d(r.xmin, r.ymin); glVertex2d(r.xmax, r.ymin); glVertex2d(r.xmax, r.ymax); glVertex2d(r.xmin, r.ymax);
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    // Left: the world (drawn 1:1) and the window rectangle
    glColor3f(0.8f, 0.8f, 0.8f);
    for (auto &pl : scene) drawPolyline(pl);
    glColor3f(1, 1, 0);
    rectOutline(win);

    // Right: viewport. Points are mapped with our own function; glScissor clips
    // everything outside the viewport (clipping algorithms are shown elsewhere).
    glColor3f(0, 1, 1);
    rectOutline(vp);
    glEnable(GL_SCISSOR_TEST);
    glScissor((int)vp.xmin, (int)vp.ymin, (int)(vp.xmax - vp.xmin), (int)(vp.ymax - vp.ymin));
    glColor3f(0.3f, 1, 0.3f);
    for (auto &pl : scene) {
        glBegin(GL_LINE_STRIP);
        for (Point p : pl) {
            Point v = windowToViewport(p, win, vp);
            glVertex2d(v.x, v.y);
        }
        glEnd();
    }
    glDisable(GL_SCISSOR_TEST);
    glFlush();
}

void special(int key, int, int) {
    double dx = 0, dy = 0;
    if (key == GLUT_KEY_LEFT) dx = -10;
    if (key == GLUT_KEY_RIGHT) dx = 10;
    if (key == GLUT_KEY_UP) dy = 10;
    if (key == GLUT_KEY_DOWN) dy = -10;
    win = {win.xmin + dx, win.ymin + dy, win.xmax + dx, win.ymax + dy};
    glutPostRedisplay();
}

void keyboard(unsigned char key, int, int) {
    double cx = (win.xmin + win.xmax) / 2, cy = (win.ymin + win.ymax) / 2;
    double hw = (win.xmax - win.xmin) / 2, hh = (win.ymax - win.ymin) / 2;
    double f = key == '+' ? 0.8 : key == '-' ? 1.25 : 1;      // smaller window = zoom in
    win = {cx - hw * f, cy - hh * f, cx + hw * f, cy + hh * f};
    glutPostRedisplay();
}

int main(int argc, char **argv) {
    buildScene();
    Point samples[] = {{60, 60}, {200, 160}, {130, 110}, {100, 180}};
    printf("Window (%.0f,%.0f)-(%.0f,%.0f) -> viewport (%.0f,%.0f)-(%.0f,%.0f)\n",
           win.xmin, win.ymin, win.xmax, win.ymax, vp.xmin, vp.ymin, vp.xmax, vp.ymax);
    for (Point w : samples) {
        Point v = windowToViewport(w, win, vp);
        printf("  world (%.0f, %.0f) -> viewport (%.1f, %.1f)\n", w.x, w.y, v.x, v.y);
    }
    printf("Arrow keys pan the window, + / - zoom.\n");

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Window to viewport transformation");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutSpecialFunc(special);
    glutKeyboardFunc(keyboard);
    glutMainLoop();
    return 0;
}
