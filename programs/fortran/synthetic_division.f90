! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - Synthetic division (Horner's scheme)
! Divides p(x) by (x - r) giving quotient q(x) and remainder p(r), printing the
! synthetic-division table as written by hand. Repeated division gives the
! Taylor coefficients p(r), p'(r), p''(r)/2!, ... about x = r.
! Build: gfortran -Wall -std=f2008 synthetic_division.f90 -o synthetic_division
! Run:   ./synthetic_division      (sample p(x) = 2x^3 - 6x^2 + 2x - 1, r = 3)
program synthetic_division
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(0:n), b(0:n), r
    integer :: i, k

    a = [2.0_dp, -6.0_dp, 2.0_dp, -1.0_dp]
    r = 3.0_dp

    print '(a)', 'Divide p(x) = 2x^3 - 6x^2 + 2x - 1 by (x - 3)'
    b(0) = a(0)
    do i = 1, n
        b(i) = a(i) + r * b(i - 1)       ! bring down, multiply by r, add
    end do
    print '(a, 4f9.2)', '  coefficients :   ', a
    print '(a, 9x, 3f9.2)', '  r * b(i-1)   :   ', r * b(0:n-1)
    print '(a, 4f9.2)', '  sums b(i)    :   ', b
    print '(a, 3f8.2)', 'Quotient q(x) coefficients: ', b(0:n-1)
    print '(a, f8.2, a)', 'Remainder = ', b(n), '  (= p(3), remainder theorem)'

    ! Repeated synthetic division -> coefficients of p in powers of (x - r)
    b = a
    do k = n, 0, -1
        do i = 1, k
            b(i) = b(i) + r * b(i - 1)
        end do
    end do
    print '(/a)', 'Repeated division: p(x) in powers of (x - 3)'
    do k = n, 0, -1
        print '(a, i1, a, f8.2)', '  coefficient of (x-3)^', n - k, ' = ', b(k)
    end do
end program synthetic_division
