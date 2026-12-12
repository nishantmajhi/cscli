! Course: CSC212 Numerical Method
! Unit 3: Numerical Differentiation and Integration - 3.2 Gaussian integration algorithm
! Gauss-Legendre quadrature with 2, 3 and 4 points. The interval [a, b] is mapped
! to [-1, 1] by x = (b - a)/2 t + (b + a)/2, so I = (b - a)/2 sum w_i f(x(t_i)).
! An n-point rule is exact for polynomials up to degree 2n - 1.
! Build: gfortran -Wall -std=f2008 gaussian_quadrature.f90 -o gaussian_quadrature
! Run:   ./gaussian_quadrature      (samples: e^x on [0, 2] and x^5 on [-1, 1])
program gaussian_quadrature
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: t(4, 4), w(4, 4), exact
    integer :: np

    ! Nodes t and weights w for n = 2, 3, 4 (column n)
    t = 0.0_dp;  w = 0.0_dp
    t(1:2, 2) = [-1.0_dp / sqrt(3.0_dp), 1.0_dp / sqrt(3.0_dp)]
    w(1:2, 2) = [1.0_dp, 1.0_dp]
    t(1:3, 3) = [-sqrt(0.6_dp), 0.0_dp, sqrt(0.6_dp)]
    w(1:3, 3) = [5.0_dp / 9.0_dp, 8.0_dp / 9.0_dp, 5.0_dp / 9.0_dp]
    t(1:4, 4) = [-0.8611363115940526_dp, -0.3399810435848563_dp, &
                  0.3399810435848563_dp,  0.8611363115940526_dp]
    w(1:4, 4) = [0.3478548451374538_dp, 0.6521451548625461_dp, &
                 0.6521451548625461_dp, 0.3478548451374538_dp]

    exact = exp(2.0_dp) - 1.0_dp
    print '(a, f14.10)', 'Integral of e^x from 0 to 2, exact = ', exact
    print '(a)', ' points     Gauss value        error'
    do np = 2, 4
        print '(i5, f20.12, es14.4)', np, gauss(1, 0.0_dp, 2.0_dp, np), &
              abs(gauss(1, 0.0_dp, 2.0_dp, np) - exact)
    end do

    print '(/a)', 'Integral of x^5 + x^4 from -1 to 1, exact = 0.4'
    print '(a)', ' points     Gauss value        error'
    do np = 2, 4
        print '(i5, f20.12, es14.4)', np, gauss(2, -1.0_dp, 1.0_dp, np), &
              abs(gauss(2, -1.0_dp, 1.0_dp, np) - 0.4_dp)
    end do
    print '(a)', '(2 points are exact up to degree 3, 3 points up to degree 5.)'

contains

    real(dp) function f(which, x)
        integer, intent(in) :: which
        real(dp), intent(in) :: x
        if (which == 1) then
            f = exp(x)
        else
            f = x**5 + x**4
        end if
    end function f

    real(dp) function gauss(which, a, b, n)
        integer, intent(in) :: which, n
        real(dp), intent(in) :: a, b
        integer :: i
        gauss = 0.0_dp
        do i = 1, n
            gauss = gauss + w(i, n) * f(which, (b - a) / 2.0_dp * t(i, n) + (b + a) / 2.0_dp)
        end do
        gauss = gauss * (b - a) / 2.0_dp
    end function gauss

end program gaussian_quadrature
