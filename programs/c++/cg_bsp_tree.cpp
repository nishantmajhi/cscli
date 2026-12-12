// Course: CSC214 Computer Graphics
// Unit 6.2 / 7.4: Binary Space Partition (BSP) Trees and the BSP Visible-Surface Method
// Builds a BSP tree from wall segments of a 2D floor plan (top view): each
// node's wall splits space into front and back half-planes; walls that
// cross the splitting line are cut in two. Traversing the tree "far side,
// node, near side" relative to the viewer gives a back-to-front order for
// painting. Click to move the viewer; the painting order is shown by colour
// (dark = first/farthest, bright = last/nearest) and printed.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_bsp_tree.cpp -o cg_bsp_tree -lglut -lGLU -lGL && ./cg_bsp_tree
#include <GL/glut.h>
#include <cstdio>
#include <memory>
#include <vector>

// ---------------------------- BSP tree (no OpenGL) ----------------------------
struct Pt { double x, y; };
struct Wall { Pt a, b; char name; };

struct Node {
    Wall wall;
    std::unique_ptr<Node> front, back;
};

// > 0: p is in front (left side) of the directed wall a->b
double side(const Wall &w, Pt p) { return (w.b.x - w.a.x) * (p.y - w.a.y) - (w.b.y - w.a.y) * (p.x - w.a.x); }

std::unique_ptr<Node> build(std::vector<Wall> walls) {
    if (walls.empty()) return nullptr;
    auto node = std::make_unique<Node>();
    node->wall = walls[0];                       // choose the first wall as the splitter
    std::vector<Wall> frontList, backList;
    for (size_t i = 1; i < walls.size(); i++) {
        Wall w = walls[i];
        double sa = side(node->wall, w.a), sb = side(node->wall, w.b);
        const double eps = 1e-9;
        if (sa >= -eps && sb >= -eps) frontList.push_back(w);
        else if (sa <= eps && sb <= eps) backList.push_back(w);
        else {                                   // straddles: split at the intersection
            double t = sa / (sa - sb);
            Pt m = {w.a.x + t * (w.b.x - w.a.x), w.a.y + t * (w.b.y - w.a.y)};
            Wall w1 = {w.a, m, w.name}, w2 = {m, w.b, w.name};
            if (sa > 0) { frontList.push_back(w1); backList.push_back(w2); }
            else { backList.push_back(w1); frontList.push_back(w2); }
        }
    }
    node->front = build(frontList);
    node->back = build(backList);
    return node;
}

// Back-to-front traversal for a viewer at 'eye'
void traverse(const Node *n, Pt eye, std::vector<Wall> &order) {
    if (!n) return;
    if (side(n->wall, eye) > 0) {                // viewer in front: draw back side first
        traverse(n->back.get(), eye, order);
        order.push_back(n->wall);
        traverse(n->front.get(), eye, order);
    } else {
        traverse(n->front.get(), eye, order);
        order.push_back(n->wall);
        traverse(n->back.get(), eye, order);
    }
}

int countNodes(const Node *n) { return n ? 1 + countNodes(n->front.get()) + countNodes(n->back.get()) : 0; }
// ------------------------------ OpenGL display ------------------------------
std::vector<Wall> walls = {{{100, 100}, {540, 100}, 'A'}, {{320, 60}, {320, 300}, 'B'}, {{150, 380}, {500, 200}, 'C'},
                           {{80, 250}, {260, 420}, 'D'}, {{420, 420}, {600, 330}, 'E'}, {{200, 160}, {450, 160}, 'F'}};
std::unique_ptr<Node> root;
Pt eye = {560, 440};

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    std::vector<Wall> order;
    traverse(root.get(), eye, order);
    glLineWidth(5);
    glBegin(GL_LINES);
    for (size_t i = 0; i < order.size(); i++) {
        float t = (i + 1.0f) / order.size();     // later = brighter
        glColor3f(0.15f + 0.85f * t, 0.15f + 0.6f * t, 0.3f);
        glVertex2d(order[i].a.x, order[i].a.y);
        glVertex2d(order[i].b.x, order[i].b.y);
    }
    glEnd();
    glLineWidth(1);
    glColor3f(1, 1, 1);
    for (const Wall &w : walls) {
        glRasterPos2d((w.a.x + w.b.x) / 2 + 6, (w.a.y + w.b.y) / 2 + 6);
        glutBitmapCharacter(GLUT_BITMAP_HELVETICA_18, w.name);
    }
    glPointSize(10);
    glColor3f(0, 1, 0);
    glBegin(GL_POINTS); glVertex2d(eye.x, eye.y); glEnd();
    glFlush();
}

void printOrder() {
    std::vector<Wall> order;
    traverse(root.get(), eye, order);
    printf("Viewer at (%.0f, %.0f), back-to-front order:", eye.x, eye.y);
    for (const Wall &w : order) printf(" %c", w.name);
    printf("\n");
}

void mouse(int b, int s, int x, int y) {
    if (b == GLUT_LEFT_BUTTON && s == GLUT_DOWN) { eye = {(double)x, 480.0 - y}; printOrder(); glutPostRedisplay(); }
}

int main(int argc, char **argv) {
    root = build(walls);
    printf("BSP tree built from %zu walls has %d nodes (walls split where needed)\n", walls.size(), countNodes(root.get()));
    printOrder();
    eye = {60, 60};
    printOrder();
    eye = {560, 440};

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("BSP tree back-to-front order (click to move the viewer)");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glutDisplayFunc(display);
    glutMouseFunc(mouse);
    glutMainLoop();
    return 0;
}
