// Course: CSC214 Computer Graphics
// Unit 8.1-8.2: Basic Illumination Models - Ambient, Diffuse, Specular (Phong Model), Attenuation
// Computes, per pixel, the intensity of a sphere lit by one point light:
//   I = ka Ia + fatt Il [ kd (N.L) + ks (R.V)^ns ]
// with fatt = 1 / (a0 + a1 d + a2 d^2). Four panels add the terms one by
// one: ambient only, + diffuse, + specular, + distance attenuation and a
// coloured light. Images are built in a software buffer.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_illumination_model.cpp -o cg_illumination_model -lglut -lGLU -lGL && ./cg_illumination_model
#include <GL/glut.h>
#include <algorithm>
#include <cmath>
#include <cstdio>

// ------------------------ Phong illumination (no OpenGL) ------------------------
struct Vec3 { double x, y, z; };
Vec3 operator+(Vec3 a, Vec3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
Vec3 operator-(Vec3 a, Vec3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
Vec3 operator*(double s, Vec3 a) { return {s * a.x, s * a.y, s * a.z}; }
double dot(Vec3 a, Vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
Vec3 normalize(Vec3 a) { double l = std::sqrt(dot(a, a)); return {a.x / l, a.y / l, a.z / l}; }

struct Material { double ka, kd, ks, ns; Vec3 color; };
struct Light { Vec3 pos; Vec3 intensity; double a0, a1, a2; };

// Returns RGB intensity (0..1) at surface point P with normal N seen from eye
Vec3 phong(Vec3 P, Vec3 N, Vec3 eye, const Material &m, const Light &l, Vec3 ambient,
           bool useDiffuse, bool useSpecular, bool useAttenuation) {
    Vec3 I = {ambient.x * m.ka * m.color.x, ambient.y * m.ka * m.color.y, ambient.z * m.ka * m.color.z};
    Vec3 Lvec = l.pos - P;
    double d = std::sqrt(dot(Lvec, Lvec));
    Vec3 L = normalize(Lvec), V = normalize(eye - P);
    double fatt = useAttenuation ? std::min(1.0, 1.0 / (l.a0 + l.a1 * d + l.a2 * d * d)) : 1.0;
    double NdotL = dot(N, L);
    if (NdotL > 0) {
        if (useDiffuse) {
            double diff = fatt * m.kd * NdotL;
            I = I + Vec3{diff * l.intensity.x * m.color.x, diff * l.intensity.y * m.color.y, diff * l.intensity.z * m.color.z};
        }
        if (useSpecular) {
            Vec3 R = 2 * NdotL * N - L;             // reflection of L about N
            double spec = fatt * m.ks * std::pow(std::max(0.0, dot(R, V)), m.ns);
            I = I + spec * l.intensity;             // highlight has the light's colour
        }
    }
    return {std::min(1.0, I.x), std::min(1.0, I.y), std::min(1.0, I.z)};
}
// ------------------------------ OpenGL display ------------------------------
const int PW = 320, PH = 240;
unsigned char image[2 * PH][2 * PW][3];

void renderPanel(int px, int py, bool diff, bool spec, bool att, Vec3 lightColor) {
    Material mat = {0.25, 0.7, 0.6, 30, {0.9, 0.3, 0.25}};
    Light light = {{3, 3, 4}, lightColor, 0.4, 0.08, 0.02};
    Vec3 eye = {0, 0, 5}, ambient = {1, 1, 1};
    double r = 1.0;
    for (int y = 0; y < PH; y++)
        for (int x = 0; x < PW; x++) {
            double sx = (x - PW / 2) / 100.0, sy = (y - PH / 2) / 100.0;
            unsigned char *pix = image[py + y][px + x];
            if (sx * sx + sy * sy > r * r) { pix[0] = 25; pix[1] = 25; pix[2] = 35; continue; }
            Vec3 P = {sx, sy, std::sqrt(r * r - sx * sx - sy * sy)};   // visible hemisphere
            Vec3 N = normalize(P);
            Vec3 I = phong(P, N, eye, mat, light, ambient, diff, spec, att);
            pix[0] = (unsigned char)(255 * I.x);
            pix[1] = (unsigned char)(255 * I.y);
            pix[2] = (unsigned char)(255 * I.z);
        }
}

void label(int x, int y, const char *s) {
    glColor3f(1, 1, 1);
    glRasterPos2i(x, y);
    while (*s) glutBitmapCharacter(GLUT_BITMAP_HELVETICA_12, *s++);
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glRasterPos2i(0, 0);
    glDrawPixels(2 * PW, 2 * PH, GL_RGB, GL_UNSIGNED_BYTE, image);
    label(10, 460, "Ambient only");
    label(330, 460, "Ambient + diffuse (Lambert)");
    label(10, 220, "Ambient + diffuse + specular (Phong)");
    label(330, 220, "With attenuation, yellow light");
    glFlush();
}

int main(int argc, char **argv) {
    Vec3 white = {1, 1, 1};
    renderPanel(0, PH, false, false, false, white);
    renderPanel(PW, PH, true, false, false, white);
    renderPanel(0, 0, true, true, false, white);
    renderPanel(PW, 0, true, true, true, {1, 0.9, 0.4});

    Material m = {0.25, 0.7, 0.6, 30, {0.9, 0.3, 0.25}};
    Light l = {{3, 3, 4}, white, 1, 0, 0};
    Vec3 P = normalize({0.4, 0.4, 0.8});
    Vec3 I = phong(P, P, {0, 0, 5}, m, l, white, true, true, false);
    printf("Intensity at surface point (%.3f, %.3f, %.3f): R=%.3f G=%.3f B=%.3f\n", P.x, P.y, P.z, I.x, I.y, I.z);

    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(2 * PW, 2 * PH);
    glutCreateWindow("Phong illumination model");
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 2 * PW, 0, 2 * PH);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
