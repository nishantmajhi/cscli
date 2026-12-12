! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - 1.2 Secant method and convergence
! Replaces f'(x) in Newton's method by the slope through the last two points;
! no bracketing needed, convergence order is about 1.618.
! Build: gfortran -Wall -std=f2008 secant_method.f90 -o secant_method
! Run:   ./secant_method      (sample f(x) = cos(x) - x*e^x, x0 = 0, x1 = 1)
program secant_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x0, x1, x2, f0, f1, tol
    integer :: iter

    x0 = 0.0_dp;  x1 = 1.0_dp;  tol = 1.0e-10_dp

    print '(a)', 'Secant method for f(x) = cos(x) - x*exp(x), x0 = 0, x1 = 1'
    print '(a)', ' iter       x(n-1)            x(n)            x(n+1)           f(x(n+1))'
    do iter = 1, 50
        f0 = f(x0);  f1 = f(x1)
        if (f1 == f0) then
            print '(a)', 'f(x0) = f(x1): secant is horizontal, cannot continue.'
            stop
        end if
        x2 = x1 - f1 * (x1 - x0) / (f1 - f0)
        print '(i4, 3f17.12, es14.4)', iter, x0, x1, x2, f(x2)
        if (abs(x2 - x1) < tol) exit
        x0 = x1;  x1 = x2
    end do

    print '(/a, f16.12)', 'Root = ', x2

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = cos(x) - x * exp(x)
    end function f

end program secant_method
