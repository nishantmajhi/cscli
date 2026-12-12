! Course: CSC212 Numerical Method
! Unit 5: Solution of Ordinary Differential Equations - 5.1 Euler's method and its accuracy
! y(n+1) = y(n) + h f(x(n), y(n)). The global error is O(h): halving h roughly
! halves the error at x = 1, as the second table shows.
! Build: gfortran -Wall -std=f2008 euler_method.f90 -o euler_method
! Run:   ./euler_method      (y' = x + y, y(0) = 1, exact 2e^x - x - 1)
program euler_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, y, h, err, prev
    integer :: i, n

    x = 0.0_dp;  y = 1.0_dp;  h = 0.1_dp
    print '(a)', 'Euler''s method for y'' = x + y, y(0) = 1, h = 0.1'
    print '(a)', '    x        y(x)          exact         error'
    print '(f6.2, 2f14.8, es12.3)', x, y, exact(x), 0.0_dp
    do i = 1, 10
        y = y + h * f(x, y)
        x = x + h
        print '(f6.2, 2f14.8, es12.3)', x, y, exact(x), abs(y - exact(x))
    end do

    print '(/a)', 'Accuracy: error at x = 1 as h is halved'
    print '(a)', '     h          y(1)          error      ratio'
    n = 10
    prev = 0.0_dp
    do while (n <= 320)
        h = 1.0_dp / n
        x = 0.0_dp;  y = 1.0_dp
        do i = 1, n
            y = y + h * f(x, y)
            x = x + h
        end do
        err = abs(y - exact(1.0_dp))
        if (prev > 0.0_dp) then
            print '(f9.5, f14.8, es12.3, f8.3)', h, y, err, prev / err
        else
            print '(f9.5, f14.8, es12.3)', h, y, err
        end if
        prev = err
        n = n * 2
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

end program euler_method
