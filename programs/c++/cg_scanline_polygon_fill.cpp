// Course: CSC214 Computer Graphics
// Unit 2.3: Area Filling - Scan Line Polygon Fill Algorithm
// Builds an edge table (ymin, ymax, x at ymin, 1/m) for an arbitrary
// (even concave) polygon; for each scan line the active edge list is
// updated, intersections are sorted and spans between pairs are filled.
// Horizontal edges are skipped, and the ymax end of an edge is excluded so
// that shared vertices are counted correctly.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_scanline_polygon_fill.cpp -o cg_scanline_polygon_fill -lglut -lGLU -lGL && ./cg_scanline_polygon_fill
#include <GL/glut.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <vector>

// --------------------- Scan line fill algorithm (no OpenGL) ---------------------
struct Point { int x, y; };
struct Edge { int ymin, ymax; double x, invSlope; };
struct Span { int y, xStart, xEnd; };

std::vector<Span> scanLineFill(const std::vector<Point> &poly) {
    std::vector<Edge> edgeTable;
    int n = poly.size(), yLow = poly[0].y, yHigh = poly[0].y;
    for (int i = 0; i < n; i++) {
        Point a = poly[i], b = poly[(i + 1) % n];
        if (a.y == b.y) continue;                     // horizontal edges are ignored
        if (a.y > b.y) std::swap(a, b);
        edgeTable.push_back({a.y, b.y, (double)a.x, (double)(b.x - a.x) / (b.y - a.y)});
        yLow = std::min(yLow, a.y);
        yHigh = std::max(yHigh, b.y);
    }
    std::vector<Span> spans;
    std::vector<Edge> active;
    for (int y = yLow; y < yHigh; y++) {
        for (const Edge &e : edgeTable)               // edges starting on this scan line
            if (e.ymin == y) active.push_back(e);
        active.erase(std::remove_if(active.begin(), active.end(),
                                    [y](const Edge &e) { return e.ymax <= y; }), active.end());
        std::sort(active.begin(), active.end(), [](const Edge &a, const Edge &b) { return a.x < b.x; });
        for (size_t i = 0; i + 1 < active.size(); i += 2)   // fill between pairs
            spans.push_back({y, (int)std::ceil(active[i].x), (int)std::floor(active[i + 1].x)});
        for (Edge &e : active) e.x += e.invSlope;    // x for the next scan line
    }
    return spans;
}
// ------------------------------ OpenGL display ------------------------------
std::vector<Point> polygon = {{100, 80}, {300, 60}, {260, 200}, {420, 120}, {540, 300},
                              {380, 420}, {300, 280}, {200, 400}, {80, 300}, {160, 220}};
std::vector<Span> spans;

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glBegin(GL_LINES);                                // one horizontal line per span
    for (const Span &s : spans) {
        float t = (s.y - 60) / 360.0f;
        glColor3f(t, 0.4f, 1 - t);
        glVertex2i(s.xStart, s.y);
        glVertex2i(s.xEnd + 1, s.y);
    }
    glEnd();
    glColor3f(1, 1, 1);                               // outline on top
    glBegin(GL_LINE_LOOP);
    for (const Point &p : polygon) glVertex2i(p.x, p.y);
    glEnd();
    glFlush();
}

int main(int argc, char **argv) {
    spans = scanLineFill(polygon);
    printf("Concave polygon with %zu vertices filled with %zu spans.\n", polygon.size(), spans.size());
    for (const Span &s : spans)
        if (s.y == 250) printf("  scan line y = 250: fill x = %d .. %d\n", s.xStart, s.xEnd);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Scan line polygon fill");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
