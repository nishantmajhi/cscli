# Course: CSC382 Automation and Robotics
# Unit 1: Introduction - Coordinate systems and robot configurations
# Converts a tool point between Cartesian, cylindrical and spherical
# coordinates, the frames behind Cartesian, cylindrical and polar robots,
# and lists the degrees of freedom of common robot anatomies.
# Run: python3 robot_coordinate_systems.py

import math


def cartesian_to_cylindrical(x, y, z):
    return math.hypot(x, y), math.degrees(math.atan2(y, x)), z


def cylindrical_to_cartesian(r, theta_deg, z):
    t = math.radians(theta_deg)
    return r * math.cos(t), r * math.sin(t), z


def cartesian_to_spherical(x, y, z):
    rho = math.sqrt(x * x + y * y + z * z)
    theta = math.degrees(math.atan2(y, x))           # base rotation (azimuth)
    phi = math.degrees(math.acos(z / rho)) if rho else 0.0   # from +z axis
    return rho, theta, phi


def spherical_to_cartesian(rho, theta_deg, phi_deg):
    t, p = math.radians(theta_deg), math.radians(phi_deg)
    return (rho * math.sin(p) * math.cos(t), rho * math.sin(p) * math.sin(t),
            rho * math.cos(p))


def fmt(v):
    return "(" + ", ".join(f"{a:8.3f}" for a in v) + ")"


if __name__ == "__main__":
    point = (0.30, 0.40, 0.50)   # metres
    cyl = cartesian_to_cylindrical(*point)
    sph = cartesian_to_spherical(*point)
    print("Tool point (Cartesian x, y, z)        :", fmt(point))
    print("Cylindrical (r, theta deg, z)         :", fmt(cyl))
    print("  back to Cartesian                   :", fmt(cylindrical_to_cartesian(*cyl)))
    print("Spherical (rho, theta deg, phi deg)   :", fmt(sph))
    print("  back to Cartesian                   :", fmt(spherical_to_cartesian(*sph)))

    print("\nRobot anatomy (arm joints only; a wrist usually adds 3 DOF):")
    anatomies = [
        ("Cartesian (PPP)", "x, y, z slides", 3),
        ("Cylindrical (RPP)", "base rotation, vertical, radial slide", 3),
        ("Polar/spherical (RRP)", "base rotation, elevation, reach", 3),
        ("SCARA (RRP)", "two horizontal revolutes, vertical slide", 3),
        ("Articulated (RRR)", "waist, shoulder, elbow", 3),
        ("Articulated + wrist", "RRR + roll, pitch, yaw", 6),
    ]
    print(f"  {'Configuration':24}{'Joints':42}{'DOF':>4}")
    for name, joints, dof in anatomies:
        print(f"  {name:24}{joints:42}{dof:>4}")
    print("\nA rigid body in space has 6 DOF (3 position + 3 orientation),")
    print("so a 6-DOF arm can reach any pose inside its work envelope.")
