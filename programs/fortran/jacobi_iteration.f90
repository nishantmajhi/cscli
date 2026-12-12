! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.3 Jacobi iteration method
! x_i(new) = (b_i - sum_{j/=i} a_ij x_j(old)) / a_ii, using only OLD values.
! Converges for diagonally dominant systems (checked first).
! Build: gfortran -Wall -std=f2008 jacobi_iteration.f90 -o jacobi_iteration
! Run:   ./jacobi_iteration      (sample 3x3 system, solution 1, -1, 1)
program jacobi_iteration
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n), b(n), x(n), x_new(n), tol
    integer :: i, iter

    ! 20x +  y - 2z =  17
    !  3x + 20y -  z = -18
    !  2x - 3y + 20z =  25
    a(1, :) = [20.0_dp,  1.0_dp, -2.0_dp]
    a(2, :) = [ 3.0_dp, 20.0_dp, -1.0_dp]
    a(3, :) = [ 2.0_dp, -3.0_dp, 20.0_dp]
    b = [17.0_dp, -18.0_dp, 25.0_dp]
    tol = 1.0e-6_dp

    do i = 1, n
        if (abs(a(i, i)) <= sum(abs(a(i, :))) - abs(a(i, i))) &
            print '(a, i1, a)', 'Warning: row ', i, ' is not diagonally dominant.'
    end do

    x = 0.0_dp
    print '(a)', ' iter        x1            x2            x3         max change'
    do iter = 1, 100
        do i = 1, n
            x_new(i) = (b(i) - dot_product(a(i, :), x) + a(i, i) * x(i)) / a(i, i)
        end do
        print '(i4, 3f14.8, es14.4)', iter, x_new, maxval(abs(x_new - x))
        if (maxval(abs(x_new - x)) < tol) exit
        x = x_new
    end do
    print '(/a, 3f12.6)', 'Solution: ', x_new
end program jacobi_iteration
