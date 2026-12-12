! Course: CSC212 Numerical Method
! Unit 6: Solution of Partial Differential Equations - 6.1 Laplace's equation (Liebmann's method)
! Engineering example: steady-state temperature in a square plate, u_xx + u_yy = 0.
! Replacing derivatives by central differences (h = k) gives the five-point formula
!   u(i,j) = [u(i+1,j) + u(i-1,j) + u(i,j+1) + u(i,j-1)] / 4,
! which Liebmann's method applies repeatedly (Gauss-Seidel) to the interior nodes.
! Build: gfortran -Wall -std=f2008 laplace_equation_liebmann.f90 -o laplace_equation_liebmann
! Run:   ./laplace_equation_liebmann      (5x5 grid: top 100, left 75, right 50, bottom 0)
program laplace_equation_liebmann
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 4              ! grid nodes 0..n in each direction
    real(dp) :: u(0:n, 0:n), old, change, tol
    integer :: i, j, iter

    ! u(i, j): i = column (x), j = row (y); j = n is the top edge
    u = 0.0_dp
    u(:, n) = 100.0_dp                       ! top
    u(0, 1:n - 1) = 75.0_dp                  ! left
    u(n, 1:n - 1) = 50.0_dp                  ! right
    u(:, 0) = 0.0_dp                         ! bottom
    tol = 1.0e-4_dp

    print '(a)', 'Liebmann iteration (interior nodes listed row by row, top row first)'
    print '(a)', ' iter    u13     u23     u33     u12     u22     u32     u11     u21     u31   max change'
    do iter = 1, 200
        change = 0.0_dp
        do j = 1, n - 1
            do i = 1, n - 1
                old = u(i, j)
                u(i, j) = (u(i + 1, j) + u(i - 1, j) + u(i, j + 1) + u(i, j - 1)) / 4.0_dp
                change = max(change, abs(u(i, j) - old))
            end do
        end do
        print '(i4, 9f8.3, es11.2)', iter, ((u(i, j), i = 1, n - 1), j = n - 1, 1, -1), change
        if (change < tol) exit
    end do

    print '(/a)', 'Final temperature grid (top edge first):'
    do j = n, 0, -1
        print '(5f9.3)', u(:, j)
    end do
end program laplace_equation_liebmann
