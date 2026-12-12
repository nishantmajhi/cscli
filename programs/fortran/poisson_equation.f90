! Course: CSC212 Numerical Method
! Unit 6: Solution of Partial Differential Equations - 6.1 Poisson's equation
! u_xx + u_yy = f(x, y) with the five-point difference formula
!   u(i+1,j) + u(i-1,j) + u(i,j+1) + u(i,j-1) - 4 u(i,j) = h^2 f(x_i, y_j),
! solved by Gauss-Seidel iteration. Sample: f = -10(x^2 + y^2 + 10) on the square
! 0 <= x, y <= 3 with u = 0 on the boundary and h = 1 (four interior nodes).
! Build: gfortran -Wall -std=f2008 poisson_equation.f90 -o poisson_equation
! Run:   ./poisson_equation      (no input)
program poisson_equation
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3              ! nodes 0..n each way
    real(dp) :: u(0:n, 0:n), h, old, change
    integer :: i, j, iter

    h = 1.0_dp
    u = 0.0_dp                               ! boundary values (and initial guess)

    print '(a)', 'Gauss-Seidel iteration for the Poisson equation'
    print '(a)', ' iter    u(1,1)      u(2,1)      u(1,2)      u(2,2)    max change'
    do iter = 1, 100
        change = 0.0_dp
        do j = 1, n - 1
            do i = 1, n - 1
                old = u(i, j)
                u(i, j) = (u(i + 1, j) + u(i - 1, j) + u(i, j + 1) + u(i, j - 1) &
                           - h**2 * f(i * h, j * h)) / 4.0_dp
                change = max(change, abs(u(i, j) - old))
            end do
        end do
        print '(i4, 4f12.5, es12.3)', iter, u(1, 1), u(2, 1), u(1, 2), u(2, 2), change
        if (change < 1.0e-6_dp) exit
    end do

    print '(/a)', 'Solution grid (y = 3 at the top):'
    do j = n, 0, -1
        print '(4f10.4)', u(:, j)
    end do

contains

    real(dp) function f(x, y)
        real(dp), intent(in) :: x, y
        f = -10.0_dp * (x**2 + y**2 + 10.0_dp)
    end function f

end program poisson_equation
