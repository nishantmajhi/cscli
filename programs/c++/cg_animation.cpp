// Course: CSC214 Computer Graphics
// Unit 10: OpenGL - Simple Animation with Double Buffering and a Timer
// A bouncing ball (with gravity, squash on impact and a fading trail) and a
// small solar system built from nested transformations (glPushMatrix /
// glPopMatrix). glutTimerFunc advances the simulation about 60 times a
// second and glutSwapBuffers shows each finished frame without flicker.
// Keys: space pauses, f/s change speed, Esc quits.
// Requires OpenGL + GLUT (freeglut).
// Build: g++ -Wall cg_animation.cpp -o cg_animation -lglut -lGLU -lGL && ./cg_animation
#include <GL/glut.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>

double ballX = 60, ballY = 400, vx = 140, vy = 0;     // pixels and pixels/second
const double G = -600, RADIUS = 20;
double trailX[20], trailY[20];
int frame = 0;
double t = 0, speed = 1;
bool paused = false;

void disc(double cx, double cy, double rx, double ry) {
    glBegin(GL_TRIANGLE_FAN);
    glVertex2d(cx, cy);
    for (int i = 0; i <= 32; i++) glVertex2d(cx + rx * cos(i * M_PI / 16), cy + ry * sin(i * M_PI / 16));
    glEnd();
}

void display() {
    glClear(GL_COLOR_BUFFER_BIT);
    // --- bouncing ball (left part of the window) ---
    glColor3f(0.4f, 0.4f, 0.4f);
    glBegin(GL_LINES); glVertex2i(0, 40); glVertex2i(320, 40); glEnd();
    for (int i = 0; i < 20; i++) {                    // trail: older = darker
        int k = (frame + i) % 20;
        float f = i / 20.0f;
        glColor3f(0.4f * f, 0.2f * f, 0.1f * f);
        disc(trailX[k], trailY[k], 5, 5);
    }
    double squash = (ballY - 40 < RADIUS * 1.1) ? 0.75 : 1.0;   // flatten when touching the floor
    glColor3f(1, 0.5f, 0.1f);
    disc(ballX, 40 + RADIUS * squash, RADIUS / squash, RADIUS * squash);

    // --- solar system (right part) using nested transformations ---
    glPushMatrix();
    glTranslated(480, 240, 0);
    glColor3f(1, 0.9f, 0.2f);
    disc(0, 0, 30, 30);                               // sun
    glRotated(t * 30, 0, 0, 1);                       // earth's orbit
    glTranslated(110, 0, 0);
    glColor3f(0.2f, 0.5f, 1);
    disc(0, 0, 14, 14);                               // earth
    glRotated(t * 150, 0, 0, 1);                      // moon's orbit (relative to earth)
    glTranslated(30, 0, 0);
    glColor3f(0.8f, 0.8f, 0.8f);
    disc(0, 0, 5, 5);                                 // moon
    glPopMatrix();

    glutSwapBuffers();                                // show the finished frame
}

void update(int) {
    if (!paused) {
        double dt = 0.016 * speed;
        t += dt;
        vy += G * dt;                                 // gravity
        ballX += vx * dt;
        ballY += vy * dt;
        if (ballY < 40 + RADIUS) { ballY = 40 + RADIUS; vy = -vy * 0.9; }   // bounce with energy loss
        if (vy > 0 && vy < 30 && ballY < 40 + RADIUS + 1) vy = 600;         // keep it bouncing
        if (ballX < RADIUS || ballX > 320 - RADIUS) vx = -vx;
        trailX[frame % 20] = ballX;
        trailY[frame % 20] = ballY;
        frame++;
        glutPostRedisplay();
    }
    glutTimerFunc(16, update, 0);                     // about 60 frames per second
}

void keyboard(unsigned char k, int, int) {
    if (k == ' ') paused = !paused;
    if (k == 'f') speed *= 1.5;
    if (k == 's') speed /= 1.5;
    if (k == 27) exit(0);
}

int main(int argc, char **argv) {
    for (int i = 0; i < 20; i++) { trailX[i] = ballX; trailY[i] = ballY; }
    glutInit(&argc, argv);
    glutInitDisplayMode(GLUT_DOUBLE | GLUT_RGB);      // double buffering prevents flicker
    glutInitWindowSize(640, 480);
    glutCreateWindow("Animation: bouncing ball and solar system");
    glClearColor(0.05f, 0.05f, 0.1f, 1);
    glMatrixMode(GL_PROJECTION);
    gluOrtho2D(0, 640, 0, 480);
    glMatrixMode(GL_MODELVIEW);
    glutDisplayFunc(display);
    glutKeyboardFunc(keyboard);
    glutTimerFunc(16, update, 0);
    printf("space: pause, f/s: faster/slower, Esc: quit\n");
    glutMainLoop();
    return 0;
}
