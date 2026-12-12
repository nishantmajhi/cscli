! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - 1.2 Half-Interval (Bisection) method
! Halves a bracketing interval [a, b] with f(a)*f(b) < 0 until it is shorter
! than the tolerance; prints the iteration table and the predicted step count.
! Build: gfortran -Wall -std=f2008 bisection_method.f90 -o bisection_method
! Run:   ./bisection_method      (sample f(x) = x^3 - x - 2 on [1, 2])
program bisection_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: a, b, c, fa, fc, tol
    integer :: iter, max_iter

    a = 1.0_dp;  b = 2.0_dp;  tol = 1.0e-6_dp;  max_iter = 100

    if (f(a) * f(b) > 0.0_dp) then
        print '(a)', 'f(a) and f(b) have the same sign: no root is bracketed.'
        stop
    end if

    print '(a)', 'Bisection method for f(x) = x^3 - x - 2 on [1, 2]'
    ! Convergence: error after n steps <= (b - a) / 2^n
    print '(a, i3)', 'Iterations needed for tolerance 1e-6: ', &
          ceiling(log((b - a) / tol) / log(2.0_dp))
    print '(a)', ' iter         a             b             c            f(c)        b - a'

    fa = f(a)
    do iter = 1, max_iter
        c = (a + b) / 2.0_dp
        fc = f(c)
        print '(i4, 3f14.8, 2es13.4)', iter, a, b, c, fc, b - a
        if (fc == 0.0_dp .or. (b - a) / 2.0_dp < tol) exit
        if (fa * fc < 0.0_dp) then
            b = c               ! root lies in [a, c]
        else
            a = c;  fa = fc     ! root lies in [c, b]
        end if
    end do

    print '(/a, f12.8)', 'Root = ', c

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = x**3 - x - 2.0_dp
    end function f

end program bisection_method
