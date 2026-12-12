! Course: CSC212 Numerical Method
! Unit 2: Interpolation and Regression - 2.1 Newton's divided difference interpolation
! Builds the divided difference table for unequally spaced data and evaluates
! P(x) = f[x0] + f[x0,x1](x-x0) + f[x0,x1,x2](x-x0)(x-x1) + ...
! Build: gfortran -Wall -std=f2008 newton_divided_difference.f90 -o newton_divided_difference
! Run:   ./newton_divided_difference      (sample data from f(x) = x^3 - 2x + 1)
program newton_divided_difference
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 5
    real(dp) :: x(n), d(n, n), xp, p, prod
    integer :: i, j

    x = [0.0_dp, 1.0_dp, 3.0_dp, 4.0_dp, 7.0_dp]       ! unequal spacing
    d(:, 1) = x**3 - 2.0_dp*x + 1.0_dp

    ! d(i, j) = f[x_i, ..., x_{i+j-1}]
    do j = 2, n
        do i = 1, n - j + 1
            d(i, j) = (d(i + 1, j - 1) - d(i, j - 1)) / (x(i + j - 1) - x(i))
        end do
    end do

    print '(a)', 'Divided difference table'
    print '(a)', '     x        f(x)      1st DD      2nd DD      3rd DD      4th DD'
    do i = 1, n
        print '(f7.2, 5f12.4)', x(i), d(i, 1:n - i + 1)
    end do

    xp = 2.0_dp
    p = d(1, 1)
    prod = 1.0_dp
    do j = 2, n
        prod = prod * (xp - x(j - 1))
        p = p + d(1, j) * prod
    end do
    print '(/a, f10.6)', 'Newton coefficients (top diagonal):', d(1, 1)
    print '(36x, f10.6)', d(1, 2:n)
    print '(a, f6.2, a, f12.6, a, f12.6)', 'P(', xp, ') = ', p, &
          '   exact f = ', xp**3 - 2.0_dp*xp + 1.0_dp
end program newton_divided_difference
