! Course: CSC212 Numerical Method
! Unit 3: Numerical Differentiation and Integration - 3.2 Simpson's 3/8 rule (single and multi-segment)
! Fits cubics through groups of three strips:
!   I ~ 3h/8 [f0 + 3(f1 + f2 + f4 + f5 + ...) + 2(f3 + f6 + ...) + fn],  n a multiple of 3.
! Build: gfortran -Wall -std=f2008 simpson_three_eighth_rule.f90 -o simpson_three_eighth_rule
! Run:   ./simpson_three_eighth_rule      (sample: integral of sin(x) from 0 to pi)
program simpson_three_eighth_rule
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp), parameter :: pi = 3.14159265358979323846_dp
    real(dp) :: val
    integer :: n

    print '(a)', 'Integral of sin(x) from 0 to pi (exact = 2)'
    print '(a, f14.10)', 'Single application (n = 3): ', simpson38(0.0_dp, pi, 3)

    print '(/a)', 'Multi-segment Simpson''s 3/8 rule'
    print '(a)', '     n        integral          error'
    n = 3
    do while (n <= 96)
        val = simpson38(0.0_dp, pi, n)
        print '(i6, f18.12, es14.4)', n, val, abs(val - 2.0_dp)
        n = n * 2
    end do

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = sin(x)
    end function f

    real(dp) function simpson38(lo, hi, nseg)
        real(dp), intent(in) :: lo, hi
        integer, intent(in) :: nseg
        real(dp) :: h
        integer :: i
        if (mod(nseg, 3) /= 0) error stop 'Simpson 3/8 rule needs n divisible by 3'
        h = (hi - lo) / nseg
        simpson38 = f(lo) + f(hi)
        do i = 1, nseg - 1
            if (mod(i, 3) == 0) then
                simpson38 = simpson38 + 2.0_dp * f(lo + i * h)
            else
                simpson38 = simpson38 + 3.0_dp * f(lo + i * h)
            end if
        end do
        simpson38 = simpson38 * 3.0_dp * h / 8.0_dp
    end function simpson38

end program simpson_three_eighth_rule
