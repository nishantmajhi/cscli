// Course: CSC214 Computer Graphics
// Unit 5.1.1: Polygon Surfaces - Polygon Tables, Plane Equations, Surface Normals
// Stores a pyramid as a vertex table, an edge table and a surface (polygon)
// table, checks the tables for consistency, computes each face's plane
// equation Ax + By + Cz + D = 0 and outward normal (A, B, C), and classifies
// points as inside/outside the solid. Draws the mesh with its normals.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_polygon_tables.cpp -o cg_polygon_tables -lglut -lGLU -lGL && ./cg_polygon_tables
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <vector>

// ------------------------- Polygon tables (no OpenGL) -------------------------
struct Vec3 { double x, y, z; };
struct Plane { double A, B, C, D; };

std::vector<Vec3> vertexTable = {{-1, 0, -1}, {1, 0, -1}, {1, 0, 1}, {-1, 0, 1}, {0, 1.5, 0}};    // V1..V5
std::vector<std::pair<int, int>> edgeTable = {{0, 1}, {1, 2}, {2, 3}, {3, 0}, {0, 4}, {1, 4}, {2, 4}, {3, 4}};
// Each surface lists its edges; vertices are listed counter-clockwise seen from outside
std::vector<std::vector<int>> surfaceEdges = {{3, 2, 1, 0}, {0, 5, 4}, {1, 6, 5}, {2, 7, 6}, {3, 4, 7}};
std::vector<std::vector<int>> surfaceVertices = {{0, 1, 2, 3}, {0, 4, 1}, {1, 4, 2}, {2, 4, 3}, {3, 4, 0}};

// Plane through three vertices (counter-clockwise from outside -> outward normal)
Plane planeOf(const std::vector<int> &face) {
    Vec3 p1 = vertexTable[face[0]], p2 = vertexTable[face[1]], p3 = vertexTable[face[2]];
    Plane pl;
    pl.A = p1.y * (p2.z - p3.z) + p2.y * (p3.z - p1.z) + p3.y * (p1.z - p2.z);
    pl.B = p1.z * (p2.x - p3.x) + p2.z * (p3.x - p1.x) + p3.z * (p1.x - p2.x);
    pl.C = p1.x * (p2.y - p3.y) + p2.x * (p3.y - p1.y) + p3.x * (p1.y - p2.y);
    pl.D = -(p1.x * (p2.y * p3.z - p3.y * p2.z) + p2.x * (p3.y * p1.z - p1.y * p3.z) + p3.x * (p1.y * p2.z - p2.y * p1.z)) + 0.0;   // + 0.0 avoids printing -0
    return pl;
}

// Inside a convex solid if Ax + By + Cz + D < 0 for every face
bool insideSolid(Vec3 p) {
    for (auto &f : surfaceVertices) {
        Plane pl = planeOf(f);
        if (pl.A * p.x + pl.B * p.y + pl.C * p.z + pl.D > 0) return false;
    }
    return true;
}

bool consistent() {                  // every edge used by exactly two surfaces
    std::vector<int> uses(edgeTable.size(), 0);
    for (auto &s : surfaceEdges) for (int e : s) uses[e]++;
    for (int u : uses) if (u != 2) return false;
    return true;
}
// ------------------------------ OpenGL display ------------------------------
double spin = 0;

void display() {
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glLoadIdentity();
    gluLookAt(3, 2.5, 4, 0, 0.5, 0, 0, 1, 0);
    glRotated(spin, 0, 1, 0);
    float colors[5][3] = {{0.5f, 0.5f, 0.5f}, {0.9f, 0.3f, 0.3f}, {0.3f, 0.9f, 0.3f}, {0.3f, 0.4f, 0.9f}, {0.9f, 0.8f, 0.2f}};
    for (size_t s = 0; s < surfaceVertices.size(); s++) {
        glColor3fv(colors[s]);
        glBegin(GL_POLYGON);
        for (int v : surfaceVertices[s]) glVertex3d(vertexTable[v].x, vertexTable[v].y, vertexTable[v].z);
        glEnd();
        // normal drawn from the face centre
        Vec3 c = {0, 0, 0};
        for (int v : surfaceVertices[s]) { c.x += vertexTable[v].x; c.y += vertexTable[v].y; c.z += vertexTable[v].z; }
        double n = surfaceVertices[s].size();
        c = {c.x / n, c.y / n, c.z / n};
        Plane pl = planeOf(surfaceVertices[s]);
        double len = sqrt(pl.A * pl.A + pl.B * pl.B + pl.C * pl.C);
        glColor3f(1, 1, 1);
        glBegin(GL_LINES);
        glVertex3d(c.x, c.y, c.z);
        glVertex3d(c.x + 0.6 * pl.A / len, c.y + 0.6 * pl.B / len, c.z + 0.6 * pl.C / len);
        glEnd();
    }
    glColor3f(0, 0, 0);                                    // edges from the edge table
    glBegin(GL_LINES);
    for (auto &e : edgeTable) {
        Vec3 a = vertexTable[e.first], b = vertexTable[e.second];
        glVertex3d(a.x, a.y, a.z); glVertex3d(b.x, b.y, b.z);
    }
    glEnd();
    glutSwapBuffers();
}

void timer(int) { spin += 1; glutPostRedisplay(); glutTimerFunc(30, timer, 0); }

int main(int argc, char **argv) {
    printf("Vertex table:\n");
    for (size_t i = 0; i < vertexTable.size(); i++)
        printf("  V%zu: (%.1f, %.1f, %.1f)\n", i + 1, vertexTable[i].x, vertexTable[i].y, vertexTable[i].z);
    printf("Edge table:\n");
    for (size_t i = 0; i < edgeTable.size(); i++)
        printf("  E%zu: V%d, V%d\n", i + 1, edgeTable[i].first + 1, edgeTable[i].second + 1);
    printf("Surface table and plane equations:\n");
    for (size_t s = 0; s < surfaceEdges.size(); s++) {
        printf("  S%zu: edges", s + 1);
        for (int e : surfaceEdges[s]) printf(" E%d", e + 1);
        Plane p = planeOf(surfaceVertices[s]);
        printf("   plane %.2fx + %.2fy + %.2fz + %.2f = 0, normal (%.2f, %.2f, %.2f)\n", p.A, p.B, p.C, p.D, p.A, p.B, p.C);
    }
    printf("Tables consistent (each edge shared by two surfaces): %s\n", consistent() ? "yes" : "no");
    Vec3 tests[] = {{0, 0.5, 0}, {0, 2, 0}, {0.9, 0.1, 0.9}, {0.9, 1.0, 0.9}};
    for (Vec3 t : tests)
        printf("Point (%.1f, %.1f, %.1f) is %s the pyramid\n", t.x, t.y, t.z, insideSolid(t) ? "inside" : "outside");

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB | GLUT_DEPTH);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Polygon tables, plane equations and normals");
    glClearColor(0.1f, 0.1f, 0.15f, 1);
    glEnable(GL_DEPTH_TEST);
    glMatrixMode(GL_PROJECTION);
    gluPerspective(40, 640.0 / 480, 0.5, 50);
    glMatrixMode(GL_MODELVIEW);
    glutDisplayFunc(display);
    glutTimerFunc(30, timer, 0);
    glutMainLoop();
    return 0;
}
