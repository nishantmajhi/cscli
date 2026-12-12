! Course: CSC212 Numerical Method
! Unit 3: Numerical Differentiation and Integration - 3.2 Romberg integration
! Column 1 holds trapezoidal estimates with 1, 2, 4, ... strips; each later column
! applies Richardson extrapolation  R(i,j) = (4^(j-1) R(i,j-1) - R(i-1,j-1)) / (4^(j-1) - 1).
! Build: gfortran -Wall -std=f2008 romberg_integration.f90 -o romberg_integration
! Run:   ./romberg_integration      (sample: integral of 1/(1 + x) from 0 to 1 = ln 2)
program romberg_integration
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: levels = 5
    real(dp) :: r(levels, levels), a, b, h, s
    integer :: i, j, k

    a = 0.0_dp;  b = 1.0_dp
    r = 0.0_dp

    h = b - a
    r(1, 1) = h / 2.0_dp * (f(a) + f(b))
    do i = 2, levels
        ! Halve h; the new trapezoidal value reuses the old one plus the midpoints
        h = h / 2.0_dp
        s = 0.0_dp
        do k = 1, 2**(i - 2)
            s = s + f(a + (2 * k - 1) * h)
        end do
        r(i, 1) = r(i - 1, 1) / 2.0_dp + h * s
        do j = 2, i
            r(i, j) = (4.0_dp**(j - 1) * r(i, j - 1) - r(i - 1, j - 1)) / (4.0_dp**(j - 1) - 1.0_dp)
        end do
    end do

    print '(a)', 'Romberg table for integral of 1/(1+x) from 0 to 1'
    print '(a)', '  strips   R(i,1) trap    R(i,2) Simpson   R(i,3) Boole     R(i,4)           R(i,5)'
    do i = 1, levels
        print '(i6, 5f17.12)', 2**(i - 1), r(i, 1:i)
    end do
    print '(/a, f16.12)', 'Best estimate R(5,5) = ', r(levels, levels)
    print '(a, f16.12, a, es10.2)', 'Exact ln 2          = ', log(2.0_dp), &
          '   error = ', abs(r(levels, levels) - log(2.0_dp))

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = 1.0_dp / (1.0_dp + x)
    end function f

end program romberg_integration
