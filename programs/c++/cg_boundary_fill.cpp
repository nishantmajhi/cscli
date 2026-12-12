// Course: CSC214 Computer Graphics
// Unit 2.3: Area Filling - Boundary Fill Algorithm (4-connected and 8-connected)
// Starting from a seed point inside a region, pixels are coloured until the
// boundary colour is reached. The algorithm works on a software frame
// buffer (an array) that is then shown with glDrawPixels. A small
// recursive version is shown for reference; the program uses an explicit
// stack so large regions cannot overflow the call stack. A square split by
// a diagonal line shows how 8-connected fill leaks where 4-connected does not.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_boundary_fill.cpp -o cg_boundary_fill -lglut -lGLU -lGL && ./cg_boundary_fill
#include <GL/glut.h>
#include <cstdio>
#include <cstring>
#include <stack>
#include <utility>

// -------------------- Frame buffer + boundary fill (no OpenGL) --------------------
const int W = 640, H = 480;
struct Color { unsigned char r, g, b; };
Color fb[H][W];

bool same(Color a, Color b) { return a.r == b.r && a.g == b.g && a.b == b.b; }
Color getPixel(int x, int y) { return fb[y][x]; }
void setPixel(int x, int y, Color c) { if (x >= 0 && x < W && y >= 0 && y < H) fb[y][x] = c; }

// Textbook recursive form (fine for small areas):
void boundaryFillRecursive(int x, int y, Color fill, Color boundary) {
    if (x < 0 || x >= W || y < 0 || y >= H) return;
    Color c = getPixel(x, y);
    if (!same(c, boundary) && !same(c, fill)) {
        setPixel(x, y, fill);
        boundaryFillRecursive(x + 1, y, fill, boundary);
        boundaryFillRecursive(x - 1, y, fill, boundary);
        boundaryFillRecursive(x, y + 1, fill, boundary);
        boundaryFillRecursive(x, y - 1, fill, boundary);
    }
}

// Same algorithm with an explicit stack; connectivity 4 or 8
int boundaryFill(int sx, int sy, Color fill, Color boundary, int connectivity) {
    static const int dx[8] = {1, -1, 0, 0, 1, 1, -1, -1}, dy[8] = {0, 0, 1, -1, 1, -1, 1, -1};
    std::stack<std::pair<int, int>> st;
    st.push({sx, sy});
    int count = 0;
    while (!st.empty()) {
        auto [x, y] = st.top();
        st.pop();
        if (x < 0 || x >= W || y < 0 || y >= H) continue;
        Color c = getPixel(x, y);
        if (same(c, boundary) || same(c, fill)) continue;
        setPixel(x, y, fill);
        count++;
        for (int k = 0; k < connectivity; k++) st.push({x + dx[k], y + dy[k]});
    }
    return count;
}

void rectOutline(int x1, int y1, int x2, int y2, Color c) {
    for (int x = x1; x <= x2; x++) { setPixel(x, y1, c); setPixel(x, y2, c); }
    for (int y = y1; y <= y2; y++) { setPixel(x1, y, c); setPixel(x2, y, c); }
}

void circleOutline(int xc, int yc, int r, Color c) {          // midpoint circle
    int x = 0, y = r, p = 1 - r;
    while (x <= y) {
        int pts[8][2] = {{x, y}, {-x, y}, {x, -y}, {-x, -y}, {y, x}, {-y, x}, {y, -x}, {-y, -x}};
        for (auto &q : pts) setPixel(xc + q[0], yc + q[1], c);
        x++;
        if (p < 0) p += 2 * x + 1; else { y--; p += 2 * (x - y) + 1; }
    }
}
// ------------------------------ OpenGL display ------------------------------
void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glRasterPos2i(0, 0);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glDrawPixels(W, H, GL_RGB, GL_UNSIGNED_BYTE, fb);
    glFlush();
}

int main(int argc, char **argv) {
    memset(fb, 0, sizeof fb);
    Color white = {255, 255, 255}, red = {230, 50, 50}, green = {50, 200, 80}, blue = {60, 120, 255};

    // Region 1: small rectangle filled with the recursive version
    rectOutline(30, 330, 130, 430, white);
    boundaryFillRecursive(80, 380, blue, white);

    // Region 2: circle, 4-connected
    circleOutline(320, 380, 70, white);
    int n1 = boundaryFill(320, 380, green, white, 4);

    // Regions 3 and 4: a square split by a 45-degree diagonal line. The diagonal
    // pixels touch only at their corners, so the two triangles are separated
    // for a 4-connected fill but connected for an 8-connected fill.
    for (int pass = 0; pass < 2; pass++) {
        int ox = pass == 0 ? 60 : 380;
        rectOutline(ox, 40, ox + 200, 240, white);
        for (int k = 0; k <= 200; k++) setPixel(ox + k, 40 + k, white);   // diagonal
    }
    int n4 = boundaryFill(200, 80, red, white, 4);    // seed below the diagonal
    int n8 = boundaryFill(520, 80, red, white, 8);
    printf("4-connected circle fill coloured %d pixels\n", n1);
    printf("Square split by a diagonal: 4-connected filled %d pixels, 8-connected %d pixels\n", n4, n8);
    printf("(8-connected leaks across the diagonal into the other triangle)\n");

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(W, H);
    glutCreateWindow("Boundary fill: 4-connected (left) vs 8-connected (right)");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, W, 0, H);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
