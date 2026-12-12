! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.1 Inverse of matrix using Gauss-Jordan method
! Row-reduces the augmented matrix [A | I] to [I | A^-1] and checks A * A^-1 = I.
! Build: gfortran -Wall -std=f2008 matrix_inverse_gauss_jordan.f90 -o matrix_inverse_gauss_jordan
! Run:   ./matrix_inverse_gauss_jordan      (sample 3x3 matrix)
program matrix_inverse_gauss_jordan
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n), aug(n, 2 * n), inv(n, n), check(n, n), row(2 * n)
    integer :: i, k, p

    a(1, :) = [2.0_dp, 1.0_dp, 1.0_dp]
    a(2, :) = [1.0_dp, 3.0_dp, 2.0_dp]
    a(3, :) = [1.0_dp, 0.0_dp, 0.0_dp]

    ! Build [A | I]
    aug = 0.0_dp
    aug(:, 1:n) = a
    do i = 1, n
        aug(i, n + i) = 1.0_dp
    end do

    do k = 1, n
        p = maxloc(abs(aug(k:n, k)), 1) + k - 1
        if (abs(aug(p, k)) < 1.0e-12_dp) error stop 'Matrix is singular, no inverse'
        if (p /= k) then
            row = aug(k, :);  aug(k, :) = aug(p, :);  aug(p, :) = row
        end if
        aug(k, :) = aug(k, :) / aug(k, k)
        do i = 1, n
            if (i /= k) aug(i, :) = aug(i, :) - aug(i, k) * aug(k, :)
        end do
    end do
    inv = aug(:, n + 1:2 * n)

    print '(a)', 'Matrix A:'
    do i = 1, n
        print '(3f10.4)', a(i, :)
    end do
    print '(/a)', 'Inverse A^-1:'
    do i = 1, n
        print '(3f10.4)', inv(i, :)
    end do
    print '(/a)', 'Check A * A^-1 (should be the identity):'
    check = matmul(a, inv)
    do i = 1, n
        print '(3f10.4)', check(i, :)
    end do
end program matrix_inverse_gauss_jordan
