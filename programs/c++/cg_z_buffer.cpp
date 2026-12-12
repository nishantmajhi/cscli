// Course: CSC214 Computer Graphics
// Unit 7.2: Visible Surface Detection - Depth Buffer (Z-Buffer) Method
// A software rasterizer keeps a depth buffer alongside the frame buffer.
// Every triangle is scan converted; at each pixel the interpolated depth z
// is compared with depth[y][x] and the pixel is written only if it is
// nearer. Three interpenetrating triangles are drawn in arbitrary order -
// something the painter's algorithm cannot handle. Press d to view the
// depth buffer as a grey image.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_z_buffer.cpp -o cg_z_buffer -lglut -lGLU -lGL && ./cg_z_buffer
#include <GL/glut.h>
#include <algorithm>
#include <cfloat>
#include <cstdio>
#include <cstdlib>

// ------------------- Software z-buffer rasterizer (no OpenGL) -------------------
const int W = 640, H = 480;
struct Color { unsigned char r, g, b; };
struct Vertex { double x, y, z; };          // screen x, y and depth (smaller = nearer)
Color frame[H][W];
double depth[H][W];
long depthTests = 0, depthPasses = 0;

void clearBuffers() {
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) { frame[y][x] = {20, 20, 30}; depth[y][x] = DBL_MAX; }
}

double edge(Vertex a, Vertex b, double px, double py) {
    return (b.x - a.x) * (py - a.y) - (b.y - a.y) * (px - a.x);
}

void drawTriangle(Vertex a, Vertex b, Vertex c, Color col) {
    int xmin = std::max(0, (int)std::min({a.x, b.x, c.x})), xmax = std::min(W - 1, (int)std::max({a.x, b.x, c.x}));
    int ymin = std::max(0, (int)std::min({a.y, b.y, c.y})), ymax = std::min(H - 1, (int)std::max({a.y, b.y, c.y}));
    double area = edge(a, b, c.x, c.y);
    if (area == 0) return;
    for (int y = ymin; y <= ymax; y++)
        for (int x = xmin; x <= xmax; x++) {
            double px = x + 0.5, py = y + 0.5;
            double w0 = edge(b, c, px, py) / area, w1 = edge(c, a, px, py) / area, w2 = edge(a, b, px, py) / area;
            if (w0 < 0 || w1 < 0 || w2 < 0) continue;             // pixel outside the triangle
            double z = w0 * a.z + w1 * b.z + w2 * c.z;              // interpolated depth
            depthTests++;
            if (z < depth[y][x]) {                                  // nearer than what is stored?
                depth[y][x] = z;
                frame[y][x] = col;
                depthPasses++;
            }
        }
}
// ------------------------------ OpenGL display ------------------------------
Color depthImage[H][W];
bool showDepth = false;

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glRasterPos2i(0, 0);
    glDrawPixels(W, H, GL_RGB, GL_UNSIGNED_BYTE, showDepth ? depthImage : frame);
    glFlush();
}

void keyboard(unsigned char k, int, int) {
    if (k == 'd') { showDepth = !showDepth; glutPostRedisplay(); }
    if (k == 27) exit(0);
}

int main(int argc, char **argv) {
    clearBuffers();
    // Each triangle is tilted in depth so that they pierce each other
    drawTriangle({100, 80, 10}, {560, 140, 90}, {300, 420, 50}, {230, 70, 70});
    drawTriangle({80, 300, 90}, {540, 400, 10}, {380, 60, 50}, {70, 200, 90});
    drawTriangle({200, 40, 20}, {600, 300, 20}, {120, 420, 95}, {80, 120, 240});
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            unsigned char g = depth[y][x] == DBL_MAX ? 0 : (unsigned char)(255 - depth[y][x] * 2.4);
            depthImage[y][x] = {g, g, g};               // near = bright
        }
    printf("Depth tests: %ld, pixels written: %ld, rejected as hidden: %ld\n", depthTests, depthPasses, depthTests - depthPasses);
    printf("Press d to toggle between the colour image and the depth buffer.\n");

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(W, H);
    glutCreateWindow("Z-buffer (software rasterizer)");
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, W, 0, H);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutMainLoop();
    return 0;
}
