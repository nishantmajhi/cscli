! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.4 Eigenvalues by the power method
! Repeats y = A x, lambda = largest component of y, x = y / lambda. lambda tends
! to the dominant eigenvalue and x to its eigenvector. Applying the method to
! A^-1 (inverse power method, via solving A y = x) gives the smallest eigenvalue.
! Build: gfortran -Wall -std=f2008 power_method_eigenvalue.f90 -o power_method_eigenvalue
! Run:   ./power_method_eigenvalue      (sample A: eigenvalues 2 - sqrt2, 2, 2 + sqrt2)
program power_method_eigenvalue
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n), x(n), y(n), lambda, lambda_old
    integer :: iter, k

    a(1, :) = [ 2.0_dp, -1.0_dp,  0.0_dp]
    a(2, :) = [-1.0_dp,  2.0_dp, -1.0_dp]
    a(3, :) = [ 0.0_dp, -1.0_dp,  2.0_dp]

    x = [1.0_dp, 0.0_dp, 0.0_dp]
    lambda_old = 0.0_dp
    print '(a)', 'Power method (largest eigenvalue)'
    print '(a)', ' iter     lambda              x1          x2          x3'
    do iter = 1, 100
        y = matmul(a, x)
        k = maxloc(abs(y), 1)
        lambda = y(k)                 ! component of largest magnitude
        x = y / lambda
        print '(i4, f16.10, 3f12.6)', iter, lambda, x
        if (abs(lambda - lambda_old) < 1.0e-8_dp) exit
        lambda_old = lambda
    end do
    print '(a, f14.10, a, f14.10)', 'Dominant eigenvalue = ', lambda, '   exact 2+sqrt(2) = ', &
          2.0_dp + sqrt(2.0_dp)

    ! Inverse power method: power method on A^-1 (solve A y = x each step)
    x = [1.0_dp, 0.0_dp, 0.0_dp]
    lambda_old = 0.0_dp
    do iter = 1, 200
        y = solve(a, x)
        k = maxloc(abs(y), 1)
        lambda = y(k)
        x = y / lambda
        if (abs(lambda - lambda_old) < 1.0e-10_dp) exit
        lambda_old = lambda
    end do
    print '(/a, i3, a)', 'Inverse power method converged in ', iter, ' iterations'
    print '(a, f14.10, a, f14.10)', 'Smallest eigenvalue = ', 1.0_dp / lambda, &
          '   exact 2-sqrt(2) = ', 2.0_dp - sqrt(2.0_dp)
    print '(a, 3f10.6)', 'Eigenvector         = ', x

contains

    ! Solve m z = r by Gaussian elimination (m is copied, not changed)
    function solve(m, r) result(z)
        real(dp), intent(in) :: m(:, :), r(:)
        real(dp) :: z(size(r)), w(size(r), size(r)), c(size(r)), f
        integer :: i, j, nn
        nn = size(r)
        w = m;  c = r
        do j = 1, nn - 1
            do i = j + 1, nn
                f = w(i, j) / w(j, j)
                w(i, j:) = w(i, j:) - f * w(j, j:)
                c(i) = c(i) - f * c(j)
            end do
        end do
        do i = nn, 1, -1
            z(i) = (c(i) - dot_product(w(i, i + 1:nn), z(i + 1:nn))) / w(i, i)
        end do
    end function solve

end program power_method_eigenvalue
