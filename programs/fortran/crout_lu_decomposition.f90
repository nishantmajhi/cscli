! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.2 Matrix factorization: Crout's method
! Factors A = L U with ones on the diagonal of U (Doolittle puts them on L),
! then solves L y = b and U x = y.
! Build: gfortran -Wall -std=f2008 crout_lu_decomposition.f90 -o crout_lu_decomposition
! Run:   ./crout_lu_decomposition      (sample 3x3 system, solution 1, 2, 3)
program crout_lu_decomposition
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n), l(n, n), u(n, n), b(n), y(n), x(n)
    integer :: i, j

    a(1, :) = [ 2.0_dp, -1.0_dp, -2.0_dp]
    a(2, :) = [-4.0_dp,  6.0_dp,  3.0_dp]
    a(3, :) = [-4.0_dp, -2.0_dp,  8.0_dp]
    b = matmul(a, [1.0_dp, 2.0_dp, 3.0_dp])

    l = 0.0_dp;  u = 0.0_dp
    do j = 1, n
        u(j, j) = 1.0_dp
        ! Column j of L
        do i = j, n
            l(i, j) = a(i, j) - dot_product(l(i, 1:j - 1), u(1:j - 1, j))
        end do
        if (abs(l(j, j)) < 1.0e-12_dp) error stop 'Zero pivot in Crout factorization'
        ! Row j of U
        do i = j + 1, n
            u(j, i) = (a(j, i) - dot_product(l(j, 1:j - 1), u(1:j - 1, i))) / l(j, j)
        end do
    end do

    print '(a)', 'L (lower triangular):'
    do i = 1, n
        print '(3f10.4)', l(i, :)
    end do
    print '(/a)', 'U (unit upper triangular):'
    do i = 1, n
        print '(3f10.4)', u(i, :)
    end do

    do i = 1, n                              ! L y = b
        y(i) = (b(i) - dot_product(l(i, 1:i - 1), y(1:i - 1))) / l(i, i)
    end do
    do i = n, 1, -1                          ! U x = y (diagonal is 1)
        x(i) = y(i) - dot_product(u(i, i + 1:n), x(i + 1:n))
    end do

    print '(/a, 3f10.4)', 'b = ', b
    print '(a, 3f10.4)', 'y = ', y
    print '(a, 3f10.4)', 'x = ', x
end program crout_lu_decomposition
