! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - 1.2 Horner's method
! Horner's rule evaluates p(x) and p'(x) with nested multiplication (n mults).
! It is then used inside Newton's method (Newton-Horner) to find a root, and
! the polynomial is deflated to find all real roots one after another.
! Build: gfortran -Wall -std=f2008 horner_method.f90 -o horner_method
! Run:   ./horner_method      (sample p(x) = x^4 - 10x^3 + 35x^2 - 50x + 24)
program horner_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 4
    ! Coefficients from highest power down: a(0) x^n + ... + a(n)
    real(dp) :: a(0:n), work(0:n), p, dp_val, x, x_new
    integer :: deg, iter, k

    a = [1.0_dp, -10.0_dp, 35.0_dp, -50.0_dp, 24.0_dp]

    call horner(a, n, 2.5_dp, p, dp_val)
    print '(a)', 'p(x) = x^4 - 10x^3 + 35x^2 - 50x + 24'
    print '(a, f10.5, a, f10.5)', 'Horner: p(2.5) = ', p, '   p''(2.5) = ', dp_val

    ! Newton-Horner with deflation: after each root, divide p by (x - root)
    work = a
    deg = n
    x = 0.0_dp
    do k = 1, n
        print '(/a, i1, a, i1)', 'Root ', k, ' of polynomial of degree ', deg
        print '(a)', ' iter      x(n+1)              p(x(n))'
        do iter = 1, 50
            call horner(work, deg, x, p, dp_val)
            if (dp_val == 0.0_dp) exit
            x_new = x - p / dp_val
            print '(i4, f20.12, es16.4)', iter, x_new, p
            if (abs(x_new - x) < 1.0e-12_dp) exit
            x = x_new
        end do
        print '(a, f14.10)', '  root = ', x_new
        call deflate(work, deg, x_new)
        x = x_new               ! good starting guess for the next root
    end do

contains

    ! Evaluate p(x) and p'(x) by Horner's nested multiplication
    subroutine horner(c, m, x, p, dp_out)
        integer, intent(in) :: m
        real(dp), intent(in) :: c(0:), x
        real(dp), intent(out) :: p, dp_out
        integer :: i
        p = c(0)
        dp_out = 0.0_dp
        do i = 1, m
            dp_out = dp_out * x + p     ! derivative uses the previous p
            p = p * x + c(i)
        end do
    end subroutine horner

    ! Synthetic division by (x - r); the remainder is dropped
    subroutine deflate(c, m, r)
        real(dp), intent(inout) :: c(0:)
        integer, intent(inout) :: m
        real(dp), intent(in) :: r
        integer :: i
        do i = 1, m - 1
            c(i) = c(i) + r * c(i - 1)
        end do
        m = m - 1
    end subroutine deflate

end program horner_method
