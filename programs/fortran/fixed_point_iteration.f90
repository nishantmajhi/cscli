! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - 1.2 Fixed point iteration
! Rewrites f(x) = 0 as x = g(x) and iterates x(n+1) = g(x(n)). It converges
! when |g'(x)| < 1 near the root; a diverging rearrangement is shown too.
! Build: gfortran -Wall -std=f2008 fixed_point_iteration.f90 -o fixed_point_iteration
! Run:   ./fixed_point_iteration      (sample f(x) = x^2 - 2x - 3, root 3)
program fixed_point_iteration
    implicit none
    integer, parameter :: dp = kind(1.0d0)

    print '(a)', 'f(x) = x^2 - 2x - 3 = 0 has roots 3 and -1. Start x0 = 4.'
    print '(/a)', 'Form 1: x = g1(x) = sqrt(2x + 3),  |g1''(3)| = 1/3 < 1 (converges)'
    call iterate(1, 4.0_dp)
    print '(/a)', 'Form 2: x = g2(x) = (x^2 - 3) / 2,  |g2''(3)| = 3 > 1 (diverges)'
    call iterate(2, 4.0_dp)

contains

    real(dp) function g(form, x)
        integer, intent(in) :: form
        real(dp), intent(in) :: x
        if (form == 1) then
            g = sqrt(2.0_dp * x + 3.0_dp)
        else
            g = (x**2 - 3.0_dp) / 2.0_dp
        end if
    end function g

    subroutine iterate(form, x0)
        integer, intent(in) :: form
        real(dp), intent(in) :: x0
        real(dp) :: x, x_new
        integer :: iter
        x = x0
        print '(a)', ' iter        x(n)              g(x(n))          |x(n+1)-x(n)|'
        do iter = 1, 30
            x_new = g(form, x)
            print '(i4, 2es18.10, es14.4)', iter, x, x_new, abs(x_new - x)
            if (abs(x_new - x) < 1.0e-8_dp) then
                print '(a, f12.8)', 'Converged: root = ', x_new
                return
            end if
            if (abs(x_new) > 1.0e6_dp) then
                print '(a)', 'Iterates are growing without bound: diverged.'
                return
            end if
            x = x_new
        end do
        print '(a)', 'No convergence within 30 iterations.'
    end subroutine iterate

end program fixed_point_iteration
