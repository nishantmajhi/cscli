! Course: CSC212 Numerical Method
! Unit 2: Interpolation and Regression - 2.2 Least squares linear regression
! Fits y = a + b x by solving the normal equations
!   n a + b sum(x) = sum(y),   a sum(x) + b sum(x^2) = sum(xy)
! and reports residuals, sum of squared errors and the correlation coefficient.
! Build: gfortran -Wall -std=f2008 linear_regression.f90 -o linear_regression
! Run:   ./linear_regression      (built-in sample data)
program linear_regression
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 6
    real(dp) :: x(n), y(n), sx, sy, sxx, sxy, syy, a, b, r
    integer :: i

    x = [1.0_dp, 2.0_dp, 3.0_dp, 4.0_dp, 5.0_dp, 6.0_dp]
    y = [2.4_dp, 3.1_dp, 3.5_dp, 4.2_dp, 5.0_dp, 6.0_dp]

    sx = sum(x);  sy = sum(y)
    sxx = sum(x*x);  sxy = sum(x*y);  syy = sum(y*y)

    b = (n * sxy - sx * sy) / (n * sxx - sx**2)
    a = (sy - b * sx) / n
    r = (n * sxy - sx * sy) / sqrt((n * sxx - sx**2) * (n * syy - sy**2))

    print '(a)', '     x        y      x^2       xy     fitted   residual'
    do i = 1, n
        print '(6f9.3)', x(i), y(i), x(i)**2, x(i)*y(i), a + b*x(i), y(i) - (a + b*x(i))
    end do
    print '(a, 4f9.3)', 'sums:    ', sx, sy, sxx, sxy
    print '(/a, f8.4, a, f8.4, a)', 'Fitted line: y = ', a, ' + ', b, ' x'
    print '(a, f10.6)', 'Sum of squared residuals = ', sum((y - (a + b*x))**2)
    print '(a, f10.6)', 'Correlation coefficient r = ', r
    print '(a, f10.4)', 'Predicted y at x = 7: ', a + b * 7.0_dp
end program linear_regression
