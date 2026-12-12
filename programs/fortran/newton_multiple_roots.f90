! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - 1.2 Newton's method for multiple roots
! At a root of multiplicity m plain Newton converges only linearly. The modified
! step x - m*f/f' restores quadratic convergence. Both are compared here.
! Build: gfortran -Wall -std=f2008 newton_multiple_roots.f90 -o newton_multiple_roots
! Run:   ./newton_multiple_roots      (f(x) = (x-1)^2 (x+2), double root x = 1)
program newton_multiple_roots
    implicit none
    integer, parameter :: dp = kind(1.0d0)

    print '(a)', 'f(x) = x^3 - 3x + 2 = (x - 1)^2 (x + 2): double root at x = 1, x0 = 2'
    print '(/a)', 'Standard Newton:  x(n+1) = x(n) - f/f'''
    call newton(1, 2.0_dp)
    print '(/a)', 'Modified Newton (m = 2):  x(n+1) = x(n) - 2 f/f'''
    call newton(2, 2.0_dp)

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = x**3 - 3.0_dp*x + 2.0_dp
    end function f

    real(dp) function df(x)
        real(dp), intent(in) :: x
        df = 3.0_dp*x**2 - 3.0_dp
    end function df

    subroutine newton(m, x0)
        integer, intent(in) :: m
        real(dp), intent(in) :: x0
        real(dp) :: x, x_new
        integer :: iter
        x = x0
        print '(a)', ' iter        x(n)               error |x - 1|'
        do iter = 1, 60
            if (df(x) == 0.0_dp) exit
            x_new = x - m * f(x) / df(x)
            print '(i4, f22.16, es16.4)', iter, x_new, abs(x_new - 1.0_dp)
            if (abs(x_new - x) < 1.0e-10_dp) exit
            x = x_new
        end do
        print '(a, i3, a)', 'Stopped after ', iter, ' iterations.'
    end subroutine newton

end program newton_multiple_roots
