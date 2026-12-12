! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - Regula Falsi (False Position) method
! Like bisection, but the new point is where the chord joining (a, f(a)) and
! (b, f(b)) crosses the x-axis; the root always stays bracketed.
! Build: gfortran -Wall -std=f2008 false_position_method.f90 -o false_position_method
! Run:   ./false_position_method      (sample f(x) = x^3 - 2x - 5 on [2, 3])
program false_position_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: a, b, c, c_old, fa, fb, fc, tol
    integer :: iter

    a = 2.0_dp;  b = 3.0_dp;  tol = 1.0e-7_dp
    fa = f(a);  fb = f(b)
    if (fa * fb > 0.0_dp) then
        print '(a)', 'Root is not bracketed by [a, b].'
        stop
    end if

    print '(a)', 'False position method for f(x) = x^3 - 2x - 5 on [2, 3]'
    print '(a)', ' iter         a             b             c             f(c)'
    c_old = a
    do iter = 1, 100
        c = (a * fb - b * fa) / (fb - fa)     ! x-intercept of the chord
        fc = f(c)
        print '(i4, 3f14.8, es15.4)', iter, a, b, c, fc
        if (abs(c - c_old) < tol .or. fc == 0.0_dp) exit
        if (fa * fc < 0.0_dp) then
            b = c;  fb = fc
        else
            a = c;  fa = fc
        end if
        c_old = c
    end do

    print '(/a, f12.8, a, i3, a)', 'Root = ', c, '  (', iter, ' iterations)'

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = x**3 - 2.0_dp*x - 5.0_dp
    end function f

end program false_position_method
