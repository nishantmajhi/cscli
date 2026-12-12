! Course: CSC212 Numerical Method
! Unit 5: Solution of Ordinary Differential Equations - 5.2 Solving system of ODEs
! RK4 applied to a vector y: every stage computes k for all equations before
! moving on. Sample system:
!   dy1/dx = -0.5 y1,              y1(0) = 4
!   dy2/dx = 4 - 0.3 y2 - 0.1 y1,  y2(0) = 6
! Build: gfortran -Wall -std=f2008 system_of_odes_rk4.f90 -o system_of_odes_rk4
! Run:   ./system_of_odes_rk4      (h = 0.5 up to x = 2; y1 exact = 4 e^(-0.5x))
program system_of_odes_rk4
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: neq = 2
    real(dp) :: x, h, y(neq), k1(neq), k2(neq), k3(neq), k4(neq)
    integer :: i

    x = 0.0_dp;  h = 0.5_dp
    y = [4.0_dp, 6.0_dp]

    print '(a)', 'RK4 for a system of two first-order ODEs, h = 0.5'
    print '(a)', '    x         y1            y2         y1 exact'
    print '(f6.2, 3f14.8)', x, y, 4.0_dp * exp(-0.5_dp * x)
    do i = 1, 4
        k1 = h * f(x, y)
        k2 = h * f(x + h / 2.0_dp, y + k1 / 2.0_dp)
        k3 = h * f(x + h / 2.0_dp, y + k2 / 2.0_dp)
        k4 = h * f(x + h, y + k3)
        y = y + (k1 + 2.0_dp * k2 + 2.0_dp * k3 + k4) / 6.0_dp
        x = x + h
        print '(f6.2, 3f14.8)', x, y, 4.0_dp * exp(-0.5_dp * x)
    end do

contains

    ! Right-hand sides of the system, returned as a vector
    function f(x, y) result(dydx)
        real(dp), intent(in) :: x, y(neq)
        real(dp) :: dydx(neq)
        dydx(1) = -0.5_dp * y(1) + 0.0_dp * x
        dydx(2) = 4.0_dp - 0.3_dp * y(2) - 0.1_dp * y(1)
    end function f

end program system_of_odes_rk4
