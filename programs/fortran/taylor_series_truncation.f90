! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - 1.1 Review of Taylor's Theorem
! Approximates e^x and sin(x) with Taylor (Maclaurin) polynomials of increasing
! degree and prints the truncation error against the bound from the remainder.
! Build: gfortran -Wall -std=f2008 taylor_series_truncation.f90 -o taylor_series_truncation
! Run:   ./taylor_series_truncation      (no input)
program taylor_series_truncation
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, term, sum_exp, sum_sin, bound
    integer :: n

    x = 1.0_dp
    print '(a, f5.2)', 'Taylor series of e^x about 0 at x = ', x
    print '(a)', '  n     P_n(x)            True error      Remainder bound e*x^(n+1)/(n+1)!'
    term = 1.0_dp
    sum_exp = 1.0_dp
    do n = 0, 10
        if (n > 0) then
            term = term * x / n          ! x^n / n!
            sum_exp = sum_exp + term
        end if
        ! Lagrange remainder: |R_n| <= e^x * x^(n+1)/(n+1)! for 0 < xi < x
        bound = exp(x) * term * x / (n + 1)
        print '(i3, f18.12, 2es18.6)', n, sum_exp, abs(exp(x) - sum_exp), bound
    end do

    x = 0.5_dp
    print '(/a, f5.2)', 'Taylor series of sin(x) about 0 at x = ', x
    print '(a)', ' terms  degree   P(x)              True error'
    term = x
    sum_sin = 0.0_dp
    do n = 1, 6
        sum_sin = sum_sin + term
        print '(i4, i8, f18.14, es16.6)', n, 2*n - 1, sum_sin, abs(sin(x) - sum_sin)
        term = -term * x * x / real((2*n) * (2*n + 1), dp)
    end do
end program taylor_series_truncation
