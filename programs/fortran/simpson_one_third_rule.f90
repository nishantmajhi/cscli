! Course: CSC212 Numerical Method
! Unit 3: Numerical Differentiation and Integration - 3.2 Simpson's 1/3 rule (single and multi-segment)
! Fits parabolas through pairs of strips:
!   I ~ h/3 [f0 + 4(f1 + f3 + ...) + 2(f2 + f4 + ...) + fn],  n must be even.
! Build: gfortran -Wall -std=f2008 simpson_one_third_rule.f90 -o simpson_one_third_rule
! Run:   ./simpson_one_third_rule      (sample: integral of e^x from 0 to 2)
program simpson_one_third_rule
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: a, b, exact, val
    integer :: n

    a = 0.0_dp;  b = 2.0_dp
    exact = exp(2.0_dp) - 1.0_dp

    print '(a, f14.10, a)', 'Integral of e^x from 0 to 2 (exact = ', exact, ')'
    print '(a, f14.10)', 'Single application (n = 2): ', simpson13(a, b, 2)

    print '(/a)', 'Multi-segment Simpson''s 1/3 rule'
    print '(a)', '     n        integral          error'
    n = 2
    do while (n <= 64)
        val = simpson13(a, b, n)
        print '(i6, f18.12, es14.4)', n, val, abs(val - exact)
        n = n * 2
    end do
    print '(a)', 'Error falls by about 16 each time n doubles (error is O(h^4)).'

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = exp(x)
    end function f

    real(dp) function simpson13(lo, hi, nseg)
        real(dp), intent(in) :: lo, hi
        integer, intent(in) :: nseg
        real(dp) :: h
        integer :: i
        if (mod(nseg, 2) /= 0) error stop 'Simpson 1/3 rule needs an even number of strips'
        h = (hi - lo) / nseg
        simpson13 = f(lo) + f(hi)
        do i = 1, nseg - 1
            if (mod(i, 2) == 1) then
                simpson13 = simpson13 + 4.0_dp * f(lo + i * h)   ! odd points
            else
                simpson13 = simpson13 + 2.0_dp * f(lo + i * h)   ! even points
            end if
        end do
        simpson13 = simpson13 * h / 3.0_dp
    end function simpson13

end program simpson_one_third_rule
