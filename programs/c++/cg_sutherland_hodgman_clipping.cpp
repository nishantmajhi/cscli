// Course: CSC214 Computer Graphics
// Unit 3.4: Polygon Clipping - Sutherland-Hodgman Algorithm
// The polygon is clipped against each window edge in turn (left, right,
// bottom, top). For each edge S->P: in->in outputs P; in->out outputs the
// intersection; out->in outputs the intersection and P; out->out outputs
// nothing. The output of one stage is the input of the next.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_sutherland_hodgman_clipping.cpp -o cg_sutherland_hodgman_clipping -lglut -lGLU -lGL && ./cg_sutherland_hodgman_clipping
#include <GL/glut.h>
#include <cstdio>
#include <vector>

// ------------------- Sutherland-Hodgman algorithm (no OpenGL) -------------------
struct Point { double x, y; };
enum Edge { LEFT, RIGHT, BOTTOM, TOP };
double xmin = 180, ymin = 120, xmax = 460, ymax = 340;

bool inside(Point p, Edge e) {
    switch (e) {
    case LEFT: return p.x >= xmin;
    case RIGHT: return p.x <= xmax;
    case BOTTOM: return p.y >= ymin;
    default: return p.y <= ymax;
    }
}

Point intersect(Point s, Point p, Edge e) {
    double m = (p.x != s.x) ? (p.y - s.y) / (p.x - s.x) : 0;
    switch (e) {
    case LEFT: return {xmin, s.y + (xmin - s.x) * m};
    case RIGHT: return {xmax, s.y + (xmax - s.x) * m};
    case BOTTOM: return {p.x == s.x ? s.x : s.x + (ymin - s.y) / m, ymin};
    default: return {p.x == s.x ? s.x : s.x + (ymax - s.y) / m, ymax};
    }
}

std::vector<Point> clipAgainstEdge(const std::vector<Point> &in, Edge e) {
    std::vector<Point> out;
    for (size_t i = 0; i < in.size(); i++) {
        Point s = in[(i + in.size() - 1) % in.size()], p = in[i];   // edge s -> p
        bool sIn = inside(s, e), pIn = inside(p, e);
        if (sIn && pIn) out.push_back(p);                            // in -> in
        else if (sIn && !pIn) out.push_back(intersect(s, p, e));     // in -> out
        else if (!sIn && pIn) {                                      // out -> in
            out.push_back(intersect(s, p, e));
            out.push_back(p);
        }                                                            // out -> out: nothing
    }
    return out;
}

std::vector<Point> sutherlandHodgman(std::vector<Point> poly, bool trace = false) {
    const char *names[4] = {"left", "right", "bottom", "top"};
    for (int e = LEFT; e <= TOP && !poly.empty(); e++) {
        poly = clipAgainstEdge(poly, (Edge)e);
        if (trace) {
            printf("  after %-6s edge: %zu vertices:", names[e], poly.size());
            for (Point p : poly) printf(" (%.0f,%.0f)", p.x, p.y);
            printf("\n");
        }
    }
    return poly;
}
// ------------------------------ OpenGL display ------------------------------
std::vector<Point> subject = {{120, 200}, {300, 420}, {380, 260}, {560, 380}, {500, 60}, {320, 180}, {240, 40}};
std::vector<Point> clipped;

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glColor3f(1, 1, 0);
    glBegin(GL_LINE_LOOP);
    glVertex2d(xmin, ymin); glVertex2d(xmax, ymin); glVertex2d(xmax, ymax); glVertex2d(xmin, ymax);
    glEnd();
    glColor3f(1, 0.4f, 0.4f);
    glBegin(GL_LINE_LOOP);
    for (Point p : subject) glVertex2d(p.x, p.y);
    glEnd();
    glColor3f(1, 1, 1);
    glLineWidth(2);
    glBegin(GL_LINE_LOOP);
    for (Point p : clipped) glVertex2d(p.x, p.y);
    glEnd();
    glLineWidth(1);
    glFlush();
}

int main(int argc, char **argv) {
    printf("Clipping a %zu-vertex polygon to (%.0f,%.0f)-(%.0f,%.0f):\n", subject.size(), xmin, ymin, xmax, ymax);
    clipped = sutherlandHodgman(subject, true);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Sutherland-Hodgman polygon clipping");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
