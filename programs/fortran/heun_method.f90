! Course: CSC212 Numerical Method
! Unit 5: Solution of Ordinary Differential Equations - 5.1 Heun's method (modified Euler)
! Predictor (Euler):  y* = y(n) + h f(x(n), y(n))
! Corrector:          y(n+1) = y(n) + h/2 [f(x(n), y(n)) + f(x(n+1), y*)]
! The corrector may be repeated until it settles (iterated Heun).
! Build: gfortran -Wall -std=f2008 heun_method.f90 -o heun_method
! Run:   ./heun_method      (y' = x + y, y(0) = 1, h = 0.1, exact 2e^x - x - 1)
program heun_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, y, h, ypred, ycorr, yold
    integer :: i, k

    x = 0.0_dp;  y = 1.0_dp;  h = 0.1_dp

    print '(a)', 'Heun''s method for y'' = x + y, y(0) = 1, h = 0.1'
    print '(a)', '    x     predictor y*    corrected y      exact         error'
    print '(f6.2, 14x, 2f15.8)', x, y, exact(x)
    do i = 1, 10
        ypred = y + h * f(x, y)
        ycorr = y + h / 2.0_dp * (f(x, y) + f(x + h, ypred))
        print '(f6.2, 3f15.8, es12.3)', x + h, ypred, ycorr, exact(x + h), &
              abs(ycorr - exact(x + h))
        y = ycorr
        x = x + h
    end do

    ! Iterating the corrector for the first step only, to show how it settles
    print '(/a)', 'Iterated corrector for the first step (x = 0.1):'
    x = 0.0_dp;  y = 1.0_dp
    ycorr = y + h * f(x, y)
    do k = 1, 6
        yold = ycorr
        ycorr = y + h / 2.0_dp * (f(x, y) + f(x + h, yold))
        print '(a, i1, a, f14.10)', '  corrector ', k, ': y(0.1) = ', ycorr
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

end program heun_method
