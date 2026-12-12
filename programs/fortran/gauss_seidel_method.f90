! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.3 Gauss-Seidel method
! Like Jacobi, but each new x_i is used immediately in the same sweep, so it
! usually converges in about half as many iterations.
! Build: gfortran -Wall -std=f2008 gauss_seidel_method.f90 -o gauss_seidel_method
! Run:   ./gauss_seidel_method      (same sample system as jacobi_iteration.f90)
program gauss_seidel_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n), b(n), x(n), old, change, tol
    integer :: i, iter

    a(1, :) = [20.0_dp,  1.0_dp, -2.0_dp]
    a(2, :) = [ 3.0_dp, 20.0_dp, -1.0_dp]
    a(3, :) = [ 2.0_dp, -3.0_dp, 20.0_dp]
    b = [17.0_dp, -18.0_dp, 25.0_dp]
    tol = 1.0e-6_dp

    x = 0.0_dp
    print '(a)', ' iter        x1            x2            x3         max change'
    do iter = 1, 100
        change = 0.0_dp
        do i = 1, n
            old = x(i)
            x(i) = (b(i) - dot_product(a(i, :), x) + a(i, i) * x(i)) / a(i, i)
            change = max(change, abs(x(i) - old))
        end do
        print '(i4, 3f14.8, es14.4)', iter, x, change
        if (change < tol) exit
    end do
    print '(/a, 3f12.6)', 'Solution: ', x
end program gauss_seidel_method
