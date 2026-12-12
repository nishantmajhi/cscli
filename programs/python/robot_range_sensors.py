# Course: CSC382 Automation and Robotics
# Unit 2: Sensors - Ranging with acoustic, laser and triangulation sensors
# Converts raw readings to distance: ultrasonic time of flight with
# temperature-corrected speed of sound, laser time of flight and phase
# shift, and optical triangulation; also a 2D map from a simulated LIDAR scan.
# Run: python3 robot_range_sensors.py

import math

C_LIGHT = 299_792_458.0


def sound_speed(temp_c):
    return 331.3 + 0.606 * temp_c              # m/s in air


def ultrasonic_distance(echo_us, temp_c=20.0):
    return sound_speed(temp_c) * echo_us * 1e-6 / 2   # there and back


def laser_tof_distance(t_ns):
    return C_LIGHT * t_ns * 1e-9 / 2


def laser_phase_distance(phase_deg, mod_freq_hz):
    wavelength = C_LIGHT / mod_freq_hz
    return (phase_deg / 360.0) * wavelength / 2


def triangulation(baseline_m, focal_px, disparity_px):
    return baseline_m * focal_px / disparity_px


if __name__ == "__main__":
    print("Ultrasonic sensor (echo time 5830 us):")
    for temp in (0, 20, 35):
        print(f"   at {temp:2} C: c = {sound_speed(temp):6.1f} m/s,"
              f" distance = {ultrasonic_distance(5830, temp):.3f} m")
    print(f"Laser time of flight 20 ns       : {laser_tof_distance(20):.3f} m")
    print(f"Laser phase shift 90 deg @ 10 MHz: {laser_phase_distance(90, 10e6):.3f} m"
          f" (ambiguity interval {C_LIGHT/10e6/2:.2f} m)")
    print("Triangulation, baseline 0.1 m, focal 700 px:")
    for d in (70, 35, 14, 7):
        print(f"   disparity {d:3} px -> {triangulation(0.1, 700, d):.2f} m")

    # Simulated LIDAR in a 4 m x 3 m room, robot at (1, 1): ray-cast to walls.
    rx, ry, W, H = 1.0, 1.0, 4.0, 3.0
    pts = []
    for ang in range(0, 360, 15):
        a = math.radians(ang)
        dx, dy = math.cos(a), math.sin(a)
        ts = []
        if dx > 1e-9: ts.append((W - rx) / dx)
        if dx < -1e-9: ts.append(-rx / dx)
        if dy > 1e-9: ts.append((H - ry) / dy)
        if dy < -1e-9: ts.append(-ry / dy)
        r = min(ts)
        pts.append((rx + r * dx, ry + r * dy))
    print("\nLIDAR scan (every 15 deg) converted to points, drawn as a map:")
    grid = [["." for _ in range(17)] for _ in range(13)]
    for x, y in pts:
        grid[12 - round(y * 4)][round(x * 4)] = "#"
    grid[12 - round(ry * 4)][round(rx * 4)] = "R"
    for row in grid:
        print("   " + "".join(row))
