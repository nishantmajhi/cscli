! Course: CSC212 Numerical Method
! Unit 5: Solution of Ordinary Differential Equations - 5.2 Solution of higher order equations
! A 2nd order ODE y'' = g(x, y, y') becomes a system with z = y':
!   y' = z,  z' = g(x, y, z)
! solved here with RK4. Sample: y'' + 3y' + 2y = 0, y(0) = 1, y'(0) = 0.
! Build: gfortran -Wall -std=f2008 higher_order_ode.f90 -o higher_order_ode
! Run:   ./higher_order_ode      (h = 0.1 to x = 1; exact y = 2e^(-x) - e^(-2x))
program higher_order_ode
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, y, z, h, k1y, k1z, k2y, k2z, k3y, k3z, k4y, k4z
    integer :: i

    x = 0.0_dp;  y = 1.0_dp;  z = 0.0_dp;  h = 0.1_dp

    print '(a)', 'y'''' + 3y'' + 2y = 0 as the system y'' = z, z'' = -3z - 2y (RK4, h = 0.1)'
    print '(a)', '    x        y(x)         y''(x)        exact y       error'
    print '(f6.2, 3f13.8)', x, y, z, exact(x)
    do i = 1, 10
        k1y = h * z;                    k1z = h * g(x, y, z)
        k2y = h * (z + k1z / 2.0_dp);   k2z = h * g(x + h/2.0_dp, y + k1y/2.0_dp, z + k1z/2.0_dp)
        k3y = h * (z + k2z / 2.0_dp);   k3z = h * g(x + h/2.0_dp, y + k2y/2.0_dp, z + k2z/2.0_dp)
        k4y = h * (z + k3z);            k4z = h * g(x + h, y + k3y, z + k3z)
        y = y + (k1y + 2.0_dp*k2y + 2.0_dp*k3y + k4y) / 6.0_dp
        z = z + (k1z + 2.0_dp*k2z + 2.0_dp*k3z + k4z) / 6.0_dp
        x = x + h
        print '(f6.2, 3f13.8, es12.3)', x, y, z, exact(x), abs(y - exact(x))
    end do

contains

    ! y'' = g(x, y, y')
    real(dp) function g(x, y, z)
        real(dp), intent(in) :: x, y, z
        g = -3.0_dp * z - 2.0_dp * y + 0.0_dp * x
    end function g

    real(dp) function exact(t)
        real(dp), intent(in) :: t
        exact = 2.0_dp * exp(-t) - exp(-2.0_dp * t)
    end function exact

end program higher_order_ode
