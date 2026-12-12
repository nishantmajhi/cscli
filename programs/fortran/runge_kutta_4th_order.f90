! Course: CSC212 Numerical Method
! Unit 5: Solution of Ordinary Differential Equations - 5.1 Runge-Kutta 4th order method
! k1 = h f(x, y),            k2 = h f(x + h/2, y + k1/2),
! k3 = h f(x + h/2, y + k2/2), k4 = h f(x + h, y + k3),
! y(n+1) = y(n) + (k1 + 2 k2 + 2 k3 + k4) / 6.   Global error O(h^4).
! Build: gfortran -Wall -std=f2008 runge_kutta_4th_order.f90 -o runge_kutta_4th_order
! Run:   ./runge_kutta_4th_order      (y' = x + y, y(0) = 1, h = 0.1, exact 2e^x - x - 1)
program runge_kutta_4th_order
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, y, h, k1, k2, k3, k4
    integer :: i

    x = 0.0_dp;  y = 1.0_dp;  h = 0.1_dp

    print '(a)', 'RK4 for y'' = x + y, y(0) = 1, h = 0.1'
    print '(a)', '    x       k1        k2        k3        k4          y(x)          exact       error'
    print '(f6.2, 40x, 2f14.9)', x, y, exact(x)
    do i = 1, 10
        k1 = h * f(x, y)
        k2 = h * f(x + h / 2.0_dp, y + k1 / 2.0_dp)
        k3 = h * f(x + h / 2.0_dp, y + k2 / 2.0_dp)
        k4 = h * f(x + h, y + k3)
        y = y + (k1 + 2.0_dp * k2 + 2.0_dp * k3 + k4) / 6.0_dp
        x = x + h
        print '(f6.2, 4f10.6, 2f14.9, es10.2)', x, k1, k2, k3, k4, y, exact(x), abs(y - exact(x))
    end do

contains

    real(dp) function f(x, y)
        real(dp), intent(in) :: x, y
        f = x + y
    end function f

    real(dp) function exact(t)
        real(dp), intent(in) :: t
        exact = 2.0_dp * exp(t) - t - 1.0_dp
    end function exact

end program runge_kutta_4th_order
