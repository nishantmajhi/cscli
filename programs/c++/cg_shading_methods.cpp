// Course: CSC214 Computer Graphics
// Unit 8.3: Polygon Rendering Methods - Constant (Flat), Gouraud and Phong Shading
// A coarse polygon mesh of a sphere is rasterized three times by a software
// renderer with a z-buffer:
//   flat    : one intensity per polygon (from the face normal),
//   Gouraud : intensities computed at vertices and interpolated across,
//   Phong   : normals interpolated across and lighting computed per pixel.
// Gouraud loses the highlight and shows Mach bands; Phong keeps it smooth.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_shading_methods.cpp -o cg_shading_methods -lglut -lGLU -lGL && ./cg_shading_methods
#include <GL/glut.h>
#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstdio>
#include <vector>

// ------------------- Software renderer with 3 shading modes (no OpenGL) -------------------
struct Vec3 { double x, y, z; };
Vec3 operator+(Vec3 a, Vec3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
Vec3 operator-(Vec3 a, Vec3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
Vec3 operator*(double s, Vec3 a) { return {s * a.x, s * a.y, s * a.z}; }
double dot(Vec3 a, Vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
Vec3 cross(Vec3 a, Vec3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
Vec3 normalize(Vec3 a) { double l = std::sqrt(dot(a, a)); return {a.x / l, a.y / l, a.z / l}; }

const Vec3 LIGHT = normalize({-0.5, 0.6, 1.0});
const Vec3 VIEW = {0, 0, 1};

double intensity(Vec3 N) {                     // ambient + diffuse + specular (directional light)
    double I = 0.12, NL = dot(N, LIGHT);
    if (NL > 0) {
        Vec3 R = 2 * NL * N - LIGHT;
        I += 0.65 * NL + 0.5 * std::pow(std::max(0.0, dot(R, VIEW)), 25);
    }
    return std::min(1.0, I);
}

enum Mode { FLAT, GOURAUD, PHONG };
const int PW = 213, PH = 300;
unsigned char panel[3][PH][PW];
double zbuf[PH][PW];

struct Tri { Vec3 p[3], n[3]; };

void rasterize(const Tri &t, Mode mode, unsigned char img[PH][PW]) {
    // map object coordinates (-1.1..1.1) to panel pixels
    double sx[3], sy[3];
    for (int i = 0; i < 3; i++) { sx[i] = PW / 2 + t.p[i].x * 95; sy[i] = PH / 2 + t.p[i].y * 95; }
    double area = (sx[1] - sx[0]) * (sy[2] - sy[0]) - (sy[1] - sy[0]) * (sx[2] - sx[0]);
    if (area <= 0) return;                     // back face (screen-space winding)
    Vec3 faceN = normalize(cross(t.p[1] - t.p[0], t.p[2] - t.p[0]));
    double vertexI[3] = {intensity(t.n[0]), intensity(t.n[1]), intensity(t.n[2])};
    int x0 = std::max(0, (int)std::min({sx[0], sx[1], sx[2]})), x1 = std::min(PW - 1, (int)std::max({sx[0], sx[1], sx[2]}) + 1);
    int y0 = std::max(0, (int)std::min({sy[0], sy[1], sy[2]})), y1 = std::min(PH - 1, (int)std::max({sy[0], sy[1], sy[2]}) + 1);
    for (int y = y0; y <= y1; y++)
        for (int x = x0; x <= x1; x++) {
            double px = x + 0.5, py = y + 0.5;
            double w0 = ((sx[1] - px) * (sy[2] - py) - (sy[1] - py) * (sx[2] - px)) / area;
            double w1 = ((sx[2] - px) * (sy[0] - py) - (sy[2] - py) * (sx[0] - px)) / area;
            double w2 = 1 - w0 - w1;
            if (w0 < 0 || w1 < 0 || w2 < 0) continue;
            double z = w0 * t.p[0].z + w1 * t.p[1].z + w2 * t.p[2].z;
            if (z <= zbuf[y][x]) continue;     // larger z = nearer to the viewer here
            zbuf[y][x] = z;
            double I;
            if (mode == FLAT) I = intensity(faceN);
            else if (mode == GOURAUD) I = w0 * vertexI[0] + w1 * vertexI[1] + w2 * vertexI[2];
            else I = intensity(normalize(w0 * t.n[0] + w1 * t.n[1] + w2 * t.n[2]));
            img[y][x] = (unsigned char)(255 * I);
        }
}

std::vector<Tri> sphereMesh(int stacks, int slices) {
    auto pt = [](double phi, double th) { return Vec3{cos(phi) * cos(th), sin(phi), cos(phi) * sin(th)}; };
    std::vector<Tri> tris;
    for (int i = 0; i < stacks; i++)
        for (int j = 0; j < slices; j++) {
            double p0 = -M_PI / 2 + M_PI * i / stacks, p1 = -M_PI / 2 + M_PI * (i + 1) / stacks;
            double t0 = 2 * M_PI * j / slices, t1 = 2 * M_PI * (j + 1) / slices;
            Vec3 a = pt(p0, t0), b = pt(p0, t1), c = pt(p1, t1), d = pt(p1, t0);
            // on a unit sphere the vertex normal equals the position
            tris.push_back({{a, d, c}, {a, d, c}});
            tris.push_back({{a, c, b}, {a, c, b}});
        }
    return tris;
}
// ------------------------------ OpenGL display ------------------------------
void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    const char *names[3] = {"Flat (constant)", "Gouraud", "Phong"};
    for (int m = 0; m < 3; m++) {
        glRasterPos2i(m * PW, 60);
        glDrawPixels(PW, PH, GL_LUMINANCE, GL_UNSIGNED_BYTE, panel[m]);
        glColor3f(1, 1, 0.5f);
        glRasterPos2i(m * PW + 50, 380);
        for (const char *c = names[m]; *c; c++) glutBitmapCharacter(GLUT_BITMAP_HELVETICA_18, *c);
    }
    glFlush();
}

int main(int argc, char **argv) {
    std::vector<Tri> mesh = sphereMesh(8, 12);
    for (int m = 0; m < 3; m++) {
        for (int y = 0; y < PH; y++) for (int x = 0; x < PW; x++) { zbuf[y][x] = -DBL_MAX; panel[m][y][x] = 30; }
        for (const Tri &t : mesh) rasterize(t, (Mode)m, panel[m]);
    }
    int peak[3] = {0, 0, 0};
    for (int m = 0; m < 3; m++) for (int y = 0; y < PH; y++) for (int x = 0; x < PW; x++) peak[m] = std::max(peak[m], (int)panel[m][y][x]);
    printf("Sphere mesh: %zu triangles. Brightest pixel - flat: %d, Gouraud: %d, Phong: %d\n", mesh.size(), peak[0], peak[1], peak[2]);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(3 * PW, 420);
    glutCreateWindow("Flat, Gouraud and Phong shading");
    glClearColor(0, 0, 0, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 3 * PW, 0, 420);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
