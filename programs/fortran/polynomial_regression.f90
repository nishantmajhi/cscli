! Course: CSC212 Numerical Method
! Unit 2: Interpolation and Regression - 2.2 Non-linear regression: polynomial fit
! Fits y = a0 + a1 x + ... + am x^m by least squares: builds the normal
! equations sum(x^(j+k)) a_k = sum(x^j y) and solves them by Gauss elimination.
! Build: gfortran -Wall -std=f2008 polynomial_regression.f90 -o polynomial_regression
! Run:   ./polynomial_regression      (sample data, quadratic fit m = 2)
program polynomial_regression
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 7, m = 2
    real(dp) :: x(n), y(n), a(0:m, 0:m), rhs(0:m), coef(0:m), fit
    integer :: i, j, k

    x = [0.0_dp, 1.0_dp, 2.0_dp, 3.0_dp, 4.0_dp, 5.0_dp, 6.0_dp]
    y = [2.1_dp, 7.7_dp, 13.6_dp, 27.2_dp, 40.9_dp, 61.1_dp, 82.0_dp]

    ! Normal equations
    do j = 0, m
        do k = 0, m
            a(j, k) = sum(x**(j + k))
        end do
        rhs(j) = sum(x**j * y)
    end do

    print '(a)', 'Normal equations [sum x^(j+k)] a = [sum x^j y]:'
    do j = 0, m
        print '(3f12.2, a, f12.2)', a(j, :), '  |', rhs(j)
    end do

    call solve(a, rhs, coef)
    print '(/a, f9.5, a, f9.5, a, f9.5, a)', 'Fitted: y = ', coef(0), ' + ', coef(1), &
          ' x + ', coef(2), ' x^2'

    print '(a)', '     x         y       fitted    residual'
    do i = 1, n
        fit = 0.0_dp
        do k = m, 0, -1
            fit = fit * x(i) + coef(k)      ! Horner evaluation
        end do
        print '(4f10.4)', x(i), y(i), fit, y(i) - fit
    end do

contains

    ! Gauss elimination with partial pivoting on a small (m+1)x(m+1) system
    subroutine solve(mat, b, sol)
        real(dp), intent(inout) :: mat(0:, 0:), b(0:)
        real(dp), intent(out) :: sol(0:)
        integer :: p, r, c, nn
        real(dp) :: factor, tmp(0:size(b) - 1), t
        nn = size(b) - 1
        do p = 0, nn - 1
            r = maxloc(abs(mat(p:nn, p)), 1) + p - 1
            if (r /= p) then
                tmp = mat(p, :);  mat(p, :) = mat(r, :);  mat(r, :) = tmp
                t = b(p);  b(p) = b(r);  b(r) = t
            end if
            do r = p + 1, nn
                factor = mat(r, p) / mat(p, p)
                mat(r, p:nn) = mat(r, p:nn) - factor * mat(p, p:nn)
                b(r) = b(r) - factor * b(p)
            end do
        end do
        do r = nn, 0, -1
            sol(r) = b(r)
            do c = r + 1, nn
                sol(r) = sol(r) - mat(r, c) * sol(c)
            end do
            sol(r) = sol(r) / mat(r, r)
        end do
    end subroutine solve

end program polynomial_regression
