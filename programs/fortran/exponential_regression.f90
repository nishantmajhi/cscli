! Course: CSC212 Numerical Method
! Unit 2: Interpolation and Regression - 2.2 Non-linear regression: exponential fit
! Fits y = a e^(b x) by linearising: ln y = ln a + b x, then least squares on
! (x, ln y). Also fits the power curve y = a x^b via ln y = ln a + b ln x.
! Build: gfortran -Wall -std=f2008 exponential_regression.f90 -o exponential_regression
! Run:   ./exponential_regression      (built-in sample data)
program exponential_regression
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 6
    real(dp) :: x(n), y(n), a, b
    integer :: i

    x = [1.0_dp, 2.0_dp, 3.0_dp, 4.0_dp, 5.0_dp, 6.0_dp]
    y = [1.65_dp, 2.70_dp, 4.50_dp, 7.35_dp, 12.20_dp, 20.10_dp]

    ! Exponential model: Y = ln y, A = ln a
    call line_fit(x, log(y), a, b)
    a = exp(a)
    print '(a, f9.5, a, f9.5, a)', 'Exponential fit: y = ', a, ' * exp(', b, ' x)'
    print '(a)', '     x        y      ln y      fitted'
    do i = 1, n
        print '(4f10.4)', x(i), y(i), log(y(i)), a * exp(b * x(i))
    end do
    print '(a, f10.5)', 'Sum of squared errors = ', sum((y - a * exp(b * x))**2)

    ! Power model: ln y = ln a + b ln x
    call line_fit(log(x), log(y), a, b)
    a = exp(a)
    print '(/a, f9.5, a, f9.5)', 'Power fit:       y = ', a, ' * x^', b
    print '(a, f10.5)', 'Sum of squared errors = ', sum((y - a * x**b)**2)
    print '(/a)', 'The smaller error shows the exponential model suits this data better.'

contains

    ! Least squares straight line v = c0 + c1 u
    subroutine line_fit(u, v, c0, c1)
        real(dp), intent(in) :: u(:), v(:)
        real(dp), intent(out) :: c0, c1
        integer :: m
        m = size(u)
        c1 = (m * sum(u*v) - sum(u) * sum(v)) / (m * sum(u*u) - sum(u)**2)
        c0 = (sum(v) - c1 * sum(u)) / m
    end subroutine line_fit

end program exponential_regression
