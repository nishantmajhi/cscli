// Course: CSC214 Computer Graphics
// Unit 10: Introduction to OpenGL - Drawing Pixels (glDrawPixels, glRasterPos, glReadPixels)
// Builds an RGB image in a C++ array (a checkerboard and a colour gradient),
// copies it to the frame buffer with glDrawPixels, magnifies it with
// glPixelZoom, and reads one pixel back with glReadPixels.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_drawing_pixels.cpp -o cg_drawing_pixels -lglut -lGLU -lGL && ./cg_drawing_pixels
#include <GL/glut.h>
#include <cmath>
#include <cstdio>

const int W = 128, H = 128;
GLubyte checker[H][W][3];
GLubyte gradient[H][W][3];

void makeImages() {
    for (int y = 0; y < H; y++)
        for (int x = 0; x < W; x++) {
            GLubyte c = (((x / 16) + (y / 16)) % 2) ? 255 : 0;   // 16x16 squares
            checker[y][x][0] = c;
            checker[y][x][1] = c;
            checker[y][x][2] = c;
            gradient[y][x][0] = x * 2;                        // red increases to the right
            gradient[y][x][1] = y * 2;                        // green increases upward
            gradient[y][x][2] = 128;
        }
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);

    glRasterPos2i(40, 300);                   // lower-left corner of the image
    glPixelZoom(1, 1);
    glDrawPixels(W, H, GL_RGB, GL_UNSIGNED_BYTE, checker);

    glRasterPos2i(220, 300);
    glDrawPixels(W, H, GL_RGB, GL_UNSIGNED_BYTE, gradient);

    glRasterPos2i(400, 240);
    glPixelZoom(1.5f, 1.5f);                  // magnified copy
    glDrawPixels(W, H, GL_RGB, GL_UNSIGNED_BYTE, gradient);
    glPixelZoom(1, 1);

    // Individual pixels with GL_POINTS: a "hand plotted" sine wave
    glColor3f(1, 1, 0);
    glBegin(GL_POINTS);
    for (int x = 0; x < 640; x++) glVertex2i(x, 120 + (int)(60 * std::sin(x / 30.0)));
    glEnd();
    glFlush();

    GLubyte px[3];
    glReadPixels(220 + 100, 300 + 20, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, px);
    printf("glReadPixels at (320, 320): R=%d G=%d B=%d (expected about 200 40 128)\n", px[0], px[1], px[2]);
}

int main(int argc, char **argv) {
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_SINGLE | GLUT_RGB);
    glutInitWindowSize(640, 480);
    glutCreateWindow("Drawing pixels");
    glClearColor(0.2f, 0.2f, 0.2f, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    makeImages();
    glutDisplayFunc(display);
    glutMainLoop();
    return 0;
}
