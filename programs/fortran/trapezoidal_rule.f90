! Course: CSC212 Numerical Method
! Unit 3: Numerical Differentiation and Integration - 3.2 Trapezoidal and multi-segment trapezoidal rule
! Single segment: I ~ (b - a)/2 [f(a) + f(b)].
! Multi-segment (composite) with n strips: I ~ h/2 [f0 + 2(f1 + ... + f(n-1)) + fn].
! The error falls by about 4 each time n doubles (error is O(h^2)).
! Build: gfortran -Wall -std=f2008 trapezoidal_rule.f90 -o trapezoidal_rule
! Run:   ./trapezoidal_rule      (sample: integral of 1/(1 + x^2) from 0 to 1 = pi/4)
program trapezoidal_rule
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: a, b, exact, val, prev_err
    integer :: n

    a = 0.0_dp;  b = 1.0_dp
    exact = atan(1.0_dp)

    print '(a)', 'Integral of 1/(1+x^2) from 0 to 1 (exact = pi/4 = 0.785398163397)'
    print '(a, f12.8)', 'Single-segment trapezoidal rule: ', (b - a) / 2.0_dp * (f(a) + f(b))

    print '(/a)', 'Multi-segment trapezoidal rule'
    print '(a)', '     n         h          integral         error      error ratio'
    n = 1
    prev_err = 0.0_dp
    do while (n <= 256)
        val = trapezoid(a, b, n)
        if (n > 1) then
            print '(i6, f12.6, f18.12, es12.3, f10.3)', n, (b - a) / n, val, &
                  abs(val - exact), prev_err / abs(val - exact)
        else
            print '(i6, f12.6, f18.12, es12.3)', n, (b - a) / n, val, abs(val - exact)
        end if
        prev_err = abs(val - exact)
        n = n * 2
    end do

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = 1.0_dp / (1.0_dp + x**2)
    end function f

    real(dp) function trapezoid(lo, hi, nseg)
        real(dp), intent(in) :: lo, hi
        integer, intent(in) :: nseg
        real(dp) :: h
        integer :: i
        h = (hi - lo) / nseg
        trapezoid = (f(lo) + f(hi)) / 2.0_dp
        do i = 1, nseg - 1
            trapezoid = trapezoid + f(lo + i * h)
        end do
        trapezoid = trapezoid * h
    end function trapezoid

end program trapezoidal_rule
