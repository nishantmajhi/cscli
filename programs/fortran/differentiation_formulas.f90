! Course: CSC212 Numerical Method
! Unit 3: Numerical Differentiation and Integration - 3.1 Two-point and three-point formulas
! Compares forward/backward (two-point, O(h)) and central/one-sided three-point
! (O(h^2)) formulas for f'(x), plus the three-point formula for f''(x), as h shrinks.
! Build: gfortran -Wall -std=f2008 differentiation_formulas.f90 -o differentiation_formulas
! Run:   ./differentiation_formulas      (sample f(x) = sin(x) at x = 1)
program differentiation_formulas
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, h, exact1, exact2, fwd, bwd, cen, fwd3, d2
    integer :: k

    x = 1.0_dp
    exact1 = cos(x)
    exact2 = -sin(x)

    print '(a)', 'f(x) = sin(x), x = 1, exact f''(1) = cos(1) = 0.540302305868'
    print '(a)', '     h       forward(2pt)   err      backward(2pt)  err      central(3pt)   err' &
                 // '      fwd 3pt      err'
    h = 0.1_dp
    do k = 1, 5
        fwd  = (f(x + h) - f(x)) / h
        bwd  = (f(x) - f(x - h)) / h
        cen  = (f(x + h) - f(x - h)) / (2.0_dp * h)
        fwd3 = (-3.0_dp*f(x) + 4.0_dp*f(x + h) - f(x + 2.0_dp*h)) / (2.0_dp * h)
        print '(es9.1, 4(f14.9, es10.2))', h, fwd, abs(fwd - exact1), bwd, abs(bwd - exact1), &
              cen, abs(cen - exact1), fwd3, abs(fwd3 - exact1)
        h = h / 10.0_dp
    end do

    print '(/a)', 'Second derivative (three-point central): f''''(x) ~ (f(x+h) - 2f(x) + f(x-h)) / h^2'
    print '(a, f14.10)', 'exact f''''(1) = -sin(1) = ', exact2
    print '(a)', '     h        approx          error'
    h = 0.1_dp
    do k = 1, 6
        d2 = (f(x + h) - 2.0_dp*f(x) + f(x - h)) / h**2
        print '(es9.1, f16.10, es12.3)', h, d2, abs(d2 - exact2)
        h = h / 10.0_dp
    end do
    print '(a)', 'Note: for very small h, round-off error grows and accuracy is lost.'

contains

    real(dp) function f(t)
        real(dp), intent(in) :: t
        f = sin(t)
    end function f

end program differentiation_formulas
