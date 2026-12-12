! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.2 Cholesky's algorithm
! For a symmetric positive definite A, A = L L^T with
!   l(j,j) = sqrt(a(j,j) - sum l(j,k)^2),  l(i,j) = (a(i,j) - sum l(i,k) l(j,k)) / l(j,j).
! Then L y = b and L^T x = y.
! Build: gfortran -Wall -std=f2008 cholesky_decomposition.f90 -o cholesky_decomposition
! Run:   ./cholesky_decomposition      (sample SPD 3x3 system, solution 1, -1, 2)
program cholesky_decomposition
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n), l(n, n), b(n), y(n), x(n), s
    integer :: i, j

    a(1, :) = [  4.0_dp,  12.0_dp, -16.0_dp]
    a(2, :) = [ 12.0_dp,  37.0_dp, -43.0_dp]
    a(3, :) = [-16.0_dp, -43.0_dp,  98.0_dp]
    b = matmul(a, [1.0_dp, -1.0_dp, 2.0_dp])

    l = 0.0_dp
    do j = 1, n
        s = a(j, j) - sum(l(j, 1:j - 1)**2)
        if (s <= 0.0_dp) error stop 'Matrix is not positive definite'
        l(j, j) = sqrt(s)
        do i = j + 1, n
            l(i, j) = (a(i, j) - dot_product(l(i, 1:j - 1), l(j, 1:j - 1))) / l(j, j)
        end do
    end do

    print '(a)', 'L:'
    do i = 1, n
        print '(3f10.4)', l(i, :)
    end do
    print '(/a)', 'Check L * L^T (should equal A):'
    do i = 1, n
        print '(3f10.4)', matmul(l(i:i, :), transpose(l))
    end do

    do i = 1, n                              ! L y = b
        y(i) = (b(i) - dot_product(l(i, 1:i - 1), y(1:i - 1))) / l(i, i)
    end do
    do i = n, 1, -1                          ! L^T x = y
        x(i) = (y(i) - dot_product(l(i + 1:n, i), x(i + 1:n))) / l(i, i)
    end do

    print '(/a, 3f10.4)', 'b = ', b
    print '(a, 3f10.4)', 'y = ', y
    print '(a, 3f10.4)', 'x = ', x
end program cholesky_decomposition
