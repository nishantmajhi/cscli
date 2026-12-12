// Course: CSC214 Computer Graphics
// Unit 2.3: Area Filling - Flood Fill Algorithm
// Flood fill replaces every pixel that has the seed's ORIGINAL (interior)
// colour, regardless of what colour the boundary is - useful when a region
// is bounded by several colours. A multi-coloured boundary is drawn into a
// software frame buffer; clicking with the mouse floods the region under
// the cursor with the next colour.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_flood_fill.cpp -o cg_flood_fill -lglut -lGLU -lGL && ./cg_flood_fill
// Input: left-click inside any region to flood it (a few fills are done at start-up).
#include <GL/glut.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <stack>
#include <utility>

// ----------------------- Frame buffer + flood fill (no OpenGL) -----------------------
const int W = 640, H = 480;
struct Color { unsigned char r, g, b; };
Color fb[H][W];

bool same(Color a, Color b) { return a.r == b.r && a.g == b.g && a.b == b.b; }
void setPixel(int x, int y, Color c) { if (x >= 0 && x < W && y >= 0 && y < H) fb[y][x] = c; }

int floodFill(int sx, int sy, Color newColor) {      // 4-connected
    Color old = fb[sy][sx];
    if (same(old, newColor)) return 0;
    std::stack<std::pair<int, int>> st;
    st.push({sx, sy});
    int count = 0;
    while (!st.empty()) {
        auto [x, y] = st.top();
        st.pop();
        if (x < 0 || x >= W || y < 0 || y >= H || !same(fb[y][x], old)) continue;
        fb[y][x] = newColor;
        count++;
        st.push({x + 1, y}); st.push({x - 1, y}); st.push({x, y + 1}); st.push({x, y - 1});
    }
    return count;
}

void line(int x1, int y1, int x2, int y2, Color c) {   // Bresenham, all slopes
    int dx = abs(x2 - x1), dy = -abs(y2 - y1), sx = x1 < x2 ? 1 : -1, sy = y1 < y2 ? 1 : -1, err = dx + dy;
    while (true) {
        setPixel(x1, y1, c);
        if (x1 == x2 && y1 == y2) break;
        int e2 = 2 * err;
        if (e2 >= dy) { err += dy; x1 += sx; }
        if (e2 <= dx) { err += dx; y1 += sy; }
    }
}
// ------------------------------ OpenGL display ------------------------------
Color palette[] = {{240, 80, 80}, {80, 220, 120}, {90, 140, 255}, {250, 210, 60}, {200, 90, 230}};
int nextColor = 0;

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glRasterPos2i(0, 0);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glDrawPixels(W, H, GL_RGB, GL_UNSIGNED_BYTE, fb);
    glFlush();
}

void mouse(int button, int state, int x, int y) {
    if (button == GLUT_LEFT_BUTTON && state == GLUT_DOWN) {
        int n = floodFill(x, H - 1 - y, palette[nextColor++ % 5]);
        printf("Flood fill at (%d, %d): %d pixels recoloured\n", x, H - 1 - y, n);
        glutPostRedisplay();
    }
}

int main(int argc, char **argv) {
    memset(fb, 0, sizeof fb);
    Color red = {255, 0, 0}, yellow = {255, 255, 0}, cyan = {0, 255, 255}, white = {255, 255, 255};
    // A house whose outline uses four different colours
    line(170, 60, 470, 60, red);
    line(470, 60, 470, 260, yellow);
    line(470, 260, 320, 400, cyan);
    line(320, 400, 170, 260, white);
    line(170, 260, 170, 60, red);
    line(170, 260, 470, 260, white);          // splits roof from walls
    for (int x = 280; x <= 360; x++) { setPixel(x, 160, cyan); setPixel(x, 61, cyan); }   // door
    line(280, 61, 280, 160, cyan);
    line(360, 61, 360, 160, cyan);

    printf("Walls : %d pixels\n", floodFill(200, 100, palette[nextColor++]));
    printf("Roof  : %d pixels\n", floodFill(320, 300, palette[nextColor++]));
    printf("Door  : %d pixels\n", floodFill(320, 100, palette[nextColor++]));

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(W, H);
    glutCreateWindow("Flood fill (click a region)");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, W, 0, H);
    glutDisplayFunc(display);
    glutMouseFunc(mouse);
    glutMainLoop();
    return 0;
}
