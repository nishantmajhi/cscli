! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.2 Matrix factorization: Doolittle's algorithm
! Factors A = L U with ones on the diagonal of L, then solves L y = b by forward
! substitution and U x = y by back substitution.
! Build: gfortran -Wall -std=f2008 doolittle_lu_decomposition.f90 -o doolittle_lu_decomposition
! Run:   ./doolittle_lu_decomposition      (sample 3x3 system, solution 1, 2, 3)
program doolittle_lu_decomposition
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n), l(n, n), u(n, n), b(n), y(n), x(n)
    integer :: i, j

    a(1, :) = [ 2.0_dp, -1.0_dp, -2.0_dp]
    a(2, :) = [-4.0_dp,  6.0_dp,  3.0_dp]
    a(3, :) = [-4.0_dp, -2.0_dp,  8.0_dp]
    b = matmul(a, [1.0_dp, 2.0_dp, 3.0_dp])      ! right side chosen so x = (1, 2, 3)

    l = 0.0_dp;  u = 0.0_dp
    do i = 1, n
        ! Row i of U
        do j = i, n
            u(i, j) = a(i, j) - dot_product(l(i, 1:i - 1), u(1:i - 1, j))
        end do
        ! Column i of L
        l(i, i) = 1.0_dp
        do j = i + 1, n
            if (abs(u(i, i)) < 1.0e-12_dp) error stop 'Zero pivot: Doolittle needs pivoting'
            l(j, i) = (a(j, i) - dot_product(l(j, 1:i - 1), u(1:i - 1, i))) / u(i, i)
        end do
    end do

    print '(a)', 'L (unit lower triangular):'
    do i = 1, n
        print '(3f10.4)', l(i, :)
    end do
    print '(/a)', 'U (upper triangular):'
    do i = 1, n
        print '(3f10.4)', u(i, :)
    end do

    do i = 1, n                              ! L y = b
        y(i) = b(i) - dot_product(l(i, 1:i - 1), y(1:i - 1))
    end do
    do i = n, 1, -1                          ! U x = y
        x(i) = (y(i) - dot_product(u(i, i + 1:n), x(i + 1:n))) / u(i, i)
    end do

    print '(/a, 3f10.4)', 'b = ', b
    print '(a, 3f10.4)', 'y = ', y
    print '(a, 3f10.4)', 'x = ', x
    print '(a, f10.4)', 'det(A) = product of diag(U) = ', product([(u(i, i), i = 1, n)])
end program doolittle_lu_decomposition
