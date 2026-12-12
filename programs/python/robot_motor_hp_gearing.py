# Course: CSC382 Automation and Robotics
# Unit 2: Power sources - Determination of motor HP and gearing ratio
# Sizes an electric drive for a robot joint: load torque from the arm and
# payload, gear ratio to match motor speed to joint speed, reflected inertia,
# acceleration torque and the required motor horsepower (1 hp = 745.7 W).
# Run: python3 robot_motor_hp_gearing.py

import math

G = 9.81


def joint_requirements(arm_mass, arm_len, payload, joint_rpm, accel_time):
    # Worst case: arm horizontal. Arm weight acts at L/2, payload at L.
    t_gravity = G * (arm_mass * arm_len / 2 + payload * arm_len)
    inertia = arm_mass * arm_len ** 2 / 3 + payload * arm_len ** 2   # about joint
    omega = joint_rpm * 2 * math.pi / 60
    t_accel = inertia * omega / accel_time
    return t_gravity, inertia, omega, t_accel


if __name__ == "__main__":
    arm_mass, arm_len, payload = 4.0, 0.6, 2.5     # kg, m, kg
    joint_rpm, accel_time = 30.0, 0.25             # rpm, s
    motor_rpm, motor_inertia = 3000.0, 2e-5        # rated speed, kg m^2
    efficiency = 0.85                              # gearbox efficiency

    tg, J, w, ta = joint_requirements(arm_mass, arm_len, payload, joint_rpm, accel_time)
    ratio = motor_rpm / joint_rpm
    print(f"Arm {arm_mass} kg x {arm_len} m, payload {payload} kg, joint speed {joint_rpm} rpm")
    print(f"Gravity torque at joint       : {tg:8.3f} N m")
    print(f"Load inertia about joint      : {J:8.4f} kg m^2")
    print(f"Acceleration torque           : {ta:8.3f} N m (0 -> {w:.3f} rad/s in {accel_time}s)")
    total = tg + ta
    print(f"Peak joint torque             : {total:8.3f} N m")
    print(f"Gear ratio N = motor/joint rpm: {ratio:.0f} : 1")
    reflected = J / ratio ** 2
    print(f"Load inertia seen by motor    : {reflected:.3e} kg m^2"
          f" (motor rotor {motor_inertia:.1e}; ratio {reflected/motor_inertia:.2f})")
    motor_torque = total / (ratio * efficiency) + motor_inertia * (w * ratio) / accel_time
    power = motor_torque * motor_rpm * 2 * math.pi / 60
    print(f"Motor torque required         : {motor_torque:8.4f} N m")
    print(f"Motor power                   : {power:8.2f} W = {power/745.7:.3f} hp")
    print("\nEffect of gear ratio on motor torque:")
    for n in (25, 50, 100, 200):
        mt = total / (n * efficiency) + motor_inertia * (w * n) / accel_time
        print(f"   N = {n:4}: motor must run {joint_rpm*n:7.0f} rpm, torque {mt:.4f} N m")
