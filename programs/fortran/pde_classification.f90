! Course: CSC212 Numerical Method
! Unit 6: Solution of Partial Differential Equations - 6.1 Classification of PDEs
! A u_xx + B u_xy + C u_yy + (lower order terms) = 0 is elliptic if B^2 - 4AC < 0,
! parabolic if = 0 and hyperbolic if > 0. Variable coefficients can change type
! from point to point, as the last example shows.
! Build: gfortran -Wall -std=f2008 pde_classification.f90 -o pde_classification
! Run:   ./pde_classification      (built-in examples)
program pde_classification
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, y
    integer :: i

    print '(a)', 'Equation                              A      B      C    B^2-4AC   Type'
    call classify('Laplace   u_xx + u_yy = 0        ', 1.0_dp, 0.0_dp,  1.0_dp)
    call classify('Poisson   u_xx + u_yy = f(x,y)   ', 1.0_dp, 0.0_dp,  1.0_dp)
    call classify('Heat      u_t = c^2 u_xx (c = 1) ', 1.0_dp, 0.0_dp,  0.0_dp)
    call classify('Wave      u_tt = c^2 u_xx (c = 2)', 4.0_dp, 0.0_dp, -1.0_dp)
    call classify('u_xx + 4u_xy + 4u_yy = 0         ', 1.0_dp, 4.0_dp,  4.0_dp)
    call classify('u_xx + 2u_xy + 5u_yy = 0         ', 1.0_dp, 2.0_dp,  5.0_dp)

    print '(/a)', 'Variable coefficients: x u_xx + u_yy = 0 (A = x, B = 0, C = 1)'
    do i = -1, 1
        x = real(i, dp);  y = 0.0_dp
        write (*, '(a, f5.1, a, f4.1, a)', advance='no') '  at (', x, ',', y, ')  '
        call classify('', x, 0.0_dp, 1.0_dp)
    end do

contains

    subroutine classify(name, a, b, c)
        character(len=*), intent(in) :: name
        real(dp), intent(in) :: a, b, c
        real(dp) :: disc
        character(len=10) :: kind_name
        disc = b**2 - 4.0_dp * a * c
        if (disc < 0.0_dp) then
            kind_name = 'elliptic'
        else if (disc == 0.0_dp) then
            kind_name = 'parabolic'
        else
            kind_name = 'hyperbolic'
        end if
        print '(a, 3f7.1, f9.1, 3x, a)', name, a, b, c, disc, trim(kind_name)
    end subroutine classify

end program pde_classification
