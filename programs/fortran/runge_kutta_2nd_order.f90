! Course: CSC212 Numerical Method
! Unit 5: Solution of Ordinary Differential Equations - 5.1 Runge-Kutta 2nd order methods
! k1 = h f(x, y),  k2 = h f(x + p h, y + p k1),  y(n+1) = y + (1 - 1/(2p)) k1 + k2/(2p).
! p = 1/2 gives the midpoint method, p = 1 Heun's method, p = 2/3 Ralston's method.
! Build: gfortran -Wall -std=f2008 runge_kutta_2nd_order.f90 -o runge_kutta_2nd_order
! Run:   ./runge_kutta_2nd_order      (y' = -2xy^2, y(0) = 1, h = 0.1, exact 1/(1+x^2))
! (For a linear f like x + y all RK2 variants give identical results, so a
! nonlinear equation is used here to show the differences.)
program runge_kutta_2nd_order
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, ym, yh, yr, h
    integer :: i

    x = 0.0_dp;  h = 0.1_dp
    ym = 1.0_dp;  yh = 1.0_dp;  yr = 1.0_dp

    print '(a)', 'RK2 methods for y'' = -2xy^2, y(0) = 1, h = 0.1'
    print '(a)', '    x       midpoint        Heun          Ralston        exact'
    print '(f6.2, 4f14.8)', x, ym, yh, yr, exact(x)
    do i = 1, 10
        ym = rk2_step(x, ym, h, 0.5_dp)
        yh = rk2_step(x, yh, h, 1.0_dp)
        yr = rk2_step(x, yr, h, 2.0_dp / 3.0_dp)
        x = x + h
        print '(f6.2, 4f14.8)', x, ym, yh, yr, exact(x)
    end do
    print '(/a, 3es12.3)', 'Errors at x = 1 (midpoint, Heun, Ralston):', &
          abs(ym - exact(x)), abs(yh - exact(x)), abs(yr - exact(x))

contains

    real(dp) function f(x, y)
        real(dp), intent(in) :: x, y
        f = -2.0_dp * x * y**2
    end function f

    real(dp) function rk2_step(x, y, h, p)
        real(dp), intent(in) :: x, y, h, p
        real(dp) :: k1, k2
        k1 = h * f(x, y)
        k2 = h * f(x + p * h, y + p * k1)
        rk2_step = y + (1.0_dp - 1.0_dp / (2.0_dp * p)) * k1 + k2 / (2.0_dp * p)
    end function rk2_step

    real(dp) function exact(t)
        real(dp), intent(in) :: t
        exact = 1.0_dp / (1.0_dp + t**2)
    end function exact

end program runge_kutta_2nd_order
