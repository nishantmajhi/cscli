// Course: CSC214 Computer Graphics
// Unit 7.4 / 8.2: Ray Tracing (with Shadows and Reflection)
// For each pixel a primary ray is cast from the eye; the nearest sphere or
// floor intersection is the visible surface. At the hit point the Phong
// model is evaluated, a shadow ray decides whether the light is blocked, and
// a reflected ray is traced recursively (depth 3). The image is computed in
// software and displayed with glDrawPixels.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_ray_tracing.cpp -o cg_ray_tracing -lglut -lGLU -lGL && ./cg_ray_tracing
#include <GL/glut.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <vector>

// ----------------------------- Ray tracer (no OpenGL) -----------------------------
struct Vec3 { double x, y, z; };
Vec3 operator+(Vec3 a, Vec3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
Vec3 operator-(Vec3 a, Vec3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
Vec3 operator*(double s, Vec3 a) { return {s * a.x, s * a.y, s * a.z}; }
Vec3 mul(Vec3 a, Vec3 b) { return {a.x * b.x, a.y * b.y, a.z * b.z}; }
double dot(Vec3 a, Vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
Vec3 normalize(Vec3 a) { return (1 / std::sqrt(dot(a, a))) * a; }

struct Sphere { Vec3 c; double r; Vec3 color; double reflect; };
std::vector<Sphere> spheres = {{{0, 0, -5}, 1, {0.9, 0.2, 0.2}, 0.3},
                               {{2.1, -0.3, -6}, 0.7, {0.2, 0.9, 0.3}, 0.2},
                               {{-2, 0.2, -6.5}, 1.2, {0.3, 0.4, 1}, 0.6}};
const double FLOOR_Y = -1;
const Vec3 LIGHT = {-4, 6, 0}, EYE = {0, 0.5, 1};

// Smallest positive t where origin + t*dir hits the sphere (or -1)
double hitSphere(const Sphere &s, Vec3 o, Vec3 d) {
    Vec3 oc = o - s.c;
    double b = dot(oc, d), c = dot(oc, oc) - s.r * s.r, disc = b * b - c;   // |d| = 1
    if (disc < 0) return -1;
    double t = -b - std::sqrt(disc);
    if (t > 1e-6) return t;
    t = -b + std::sqrt(disc);
    return t > 1e-6 ? t : -1;
}

// Finds the nearest object: returns t, sets normal and colour
double nearest(Vec3 o, Vec3 d, Vec3 &N, Vec3 &color, double &reflect) {
    double best = 1e30;
    for (const Sphere &s : spheres) {
        double t = hitSphere(s, o, d);
        if (t > 0 && t < best) { best = t; N = normalize((o + t * d) - s.c); color = s.color; reflect = s.reflect; }
    }
    if (d.y < 0) {                                    // floor plane y = FLOOR_Y
        double t = (FLOOR_Y - o.y) / d.y;
        if (t > 1e-6 && t < best) {
            best = t;
            Vec3 p = o + t * d;
            bool check = ((int)std::floor(p.x) + (int)std::floor(p.z)) & 1;   // checkerboard
            color = check ? Vec3{0.9, 0.9, 0.9} : Vec3{0.2, 0.2, 0.2};
            N = {0, 1, 0};
            reflect = 0.15;
        }
    }
    return best < 1e30 ? best : -1;
}

Vec3 trace(Vec3 o, Vec3 d, int depth) {
    Vec3 N, color;
    double reflect;
    double t = nearest(o, d, N, color, reflect);
    if (t < 0) return {0.4 + 0.3 * d.y, 0.55 + 0.3 * d.y, 0.85};    // sky
    Vec3 P = o + t * d, L = normalize(LIGHT - P);
    Vec3 tmpN, tmpC;
    double tmpR;
    double tl = nearest(P + 1e-4 * N, L, tmpN, tmpC, tmpR);         // shadow ray
    double distL = std::sqrt(dot(LIGHT - P, LIGHT - P));
    bool shadow = tl > 0 && tl < distL;
    Vec3 result = 0.12 * color;                                       // ambient
    if (!shadow) {
        double diff = std::max(0.0, dot(N, L));
        Vec3 R = 2 * dot(N, L) * N - L;
        double spec = std::pow(std::max(0.0, dot(R, -1 * d)), 40);
        result = result + diff * color + 0.6 * spec * Vec3{1, 1, 1};
    }
    if (depth > 0 && reflect > 0) {                                   // reflected ray
        Vec3 rd = normalize(d - 2 * dot(d, N) * N);
        result = (1 - reflect) * result + reflect * trace(P + 1e-4 * N, rd, depth - 1);
    }
    return result;
}
// ------------------------------ OpenGL display ------------------------------
const int W = 640, H = 480;
unsigned char image[H][W][3];

void render() {
    double aspect = (double)W / H, fov = std::tan(30 * M_PI / 180);
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            double px = (2 * (x + 0.5) / W - 1) * aspect * fov, py = (2 * (y + 0.5) / H - 1) * fov;
            Vec3 c = trace(EYE, normalize({px, py, -1}), 3);
            image[y][x][0] = (unsigned char)(255 * std::min(1.0, c.x));
            image[y][x][1] = (unsigned char)(255 * std::min(1.0, c.y));
            image[y][x][2] = (unsigned char)(255 * std::min(1.0, c.z));
        }
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glRasterPos2i(0, 0);
    glDrawPixels(W, H, GL_RGB, GL_UNSIGNED_BYTE, image);
    glFlush();
}

int main(int argc, char **argv) {
    Vec3 N, c;
    double r;
    double t = nearest(EYE, normalize(Vec3{0, 0, -5} - EYE), N, c, r);
    printf("Ray from the eye towards the red sphere's centre hits at t = %.3f (normal %.2f %.2f %.2f)\n", t, N.x, N.y, N.z);
    render();
    printf("Rendered %dx%d image (%d primary rays)\n", W, H, W * H);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(W, H);
    glutCreateWindow("Ray tracing with shadows and reflections");
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, W, 0, H);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
