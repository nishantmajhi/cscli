! Course: CSC212 Numerical Method
! Unit 5: Solution of Ordinary Differential Equations - 5.2 Boundary value problems: shooting method
! Turns the BVP  y'' = 1.5 y^2,  y(0) = 4,  y(1) = 1  into an initial value
! problem with an unknown slope s = y'(0). Each "shot" integrates with RK4; the
! secant method adjusts s until y(1) hits the target.
! Build: gfortran -Wall -std=f2008 shooting_method.f90 -o shooting_method
! Run:   ./shooting_method      (exact solution y = 4/(1+x)^2, so y'(0) = -8)
program shooting_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: nsteps = 20
    real(dp), parameter :: xa = 0.0_dp, xb = 1.0_dp, ya = 4.0_dp, yb = 1.0_dp
    real(dp) :: s0, s1, s2, r0, r1, xs(0:nsteps), ys(0:nsteps)
    integer :: iter, i

    s0 = -5.0_dp;  s1 = -10.0_dp
    call shoot(s0, xs, ys);  r0 = ys(nsteps) - yb
    call shoot(s1, xs, ys);  r1 = ys(nsteps) - yb

    print '(a)', 'Shooting method: y'''' = 1.5 y^2, y(0) = 4, y(1) = 1'
    print '(a)', ' iter     slope s = y''(0)       y(1)          y(1) - target'
    print '(i4, f20.10, f16.10, es16.4)', 0, s0, r0 + yb, r0
    print '(i4, f20.10, f16.10, es16.4)', 1, s1, r1 + yb, r1
    do iter = 2, 30
        s2 = s1 - r1 * (s1 - s0) / (r1 - r0)       ! secant update of the slope
        call shoot(s2, xs, ys)
        s0 = s1;  r0 = r1
        s1 = s2;  r1 = ys(nsteps) - yb
        print '(i4, f20.10, f16.10, es16.4)', iter, s1, r1 + yb, r1
        if (abs(r1) < 1.0e-10_dp) exit
    end do

    print '(/a)', 'Solution with the converged slope'
    print '(a)', '    x        y(x)          exact'
    do i = 0, nsteps, 4
        print '(f6.2, 2f14.8)', xs(i), ys(i), 4.0_dp / (1.0_dp + xs(i))**2
    end do

contains

    ! Integrate y' = z, z' = 1.5 y^2 from xa to xb with z(xa) = slope
    subroutine shoot(slope, xout, yout)
        real(dp), intent(in) :: slope
        real(dp), intent(out) :: xout(0:nsteps), yout(0:nsteps)
        real(dp) :: h, x, v(2), k1(2), k2(2), k3(2), k4(2)
        integer :: k
        h = (xb - xa) / nsteps
        x = xa
        v = [ya, slope]
        xout(0) = x;  yout(0) = v(1)
        do k = 1, nsteps
            k1 = h * rhs(v)
            k2 = h * rhs(v + k1 / 2.0_dp)
            k3 = h * rhs(v + k2 / 2.0_dp)
            k4 = h * rhs(v + k3)
            v = v + (k1 + 2.0_dp * k2 + 2.0_dp * k3 + k4) / 6.0_dp
            x = x + h
            xout(k) = x;  yout(k) = v(1)
        end do
    end subroutine shoot

    function rhs(v) result(d)
        real(dp), intent(in) :: v(2)
        real(dp) :: d(2)
        d(1) = v(2)
        d(2) = 1.5_dp * v(1)**2
    end function rhs

end program shooting_method
