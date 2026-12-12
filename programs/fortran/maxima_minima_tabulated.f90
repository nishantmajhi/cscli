! Course: CSC212 Numerical Method
! Unit 3: Numerical Differentiation and Integration - 3.1 Maxima and minima of tabulated functions
! Differentiates Newton's forward polynomial (up to 3rd differences) w.r.t. s:
!   dy/ds = Dy0 + (2s - 1)/2 D2y0 + (3s^2 - 6s + 2)/6 D3y0 = 0
! solves this quadratic in s, and classifies each point by the sign of
!   d2y/ds2 = D2y0 + (s - 1) D3y0.
! Build: gfortran -Wall -std=f2008 maxima_minima_tabulated.f90 -o maxima_minima_tabulated
! Run:   ./maxima_minima_tabulated      (sample table of y = x^3 - 6x^2 + 9x + 1)
program maxima_minima_tabulated
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 5
    real(dp) :: x(n), d(n, n), h, qa, qb, qc, disc, s, xs, ys, curv
    integer :: i, j, k

    x = [0.0_dp, 1.0_dp, 2.0_dp, 3.0_dp, 4.0_dp]
    d(:, 1) = [1.0_dp, 5.0_dp, 3.0_dp, 1.0_dp, 5.0_dp]
    h = x(2) - x(1)

    do j = 2, n
        do i = 1, n - j + 1
            d(i, j) = d(i + 1, j - 1) - d(i, j - 1)
        end do
    end do
    print '(a)', 'Forward difference table'
    print '(a)', '    x       y      Dy     D2y     D3y     D4y'
    do i = 1, n
        print '(f5.1, 5f8.2)', x(i), d(i, 1:n - i + 1)
    end do

    ! dy/ds = qa s^2 + qb s + qc
    qa = d(1, 4) / 2.0_dp
    qb = d(1, 3) - d(1, 4)
    qc = d(1, 2) - d(1, 3) / 2.0_dp + d(1, 4) / 3.0_dp
    print '(/a, f8.4, a, f8.4, a, f8.4, a)', 'dy/ds = ', qa, ' s^2 + ', qb, ' s + ', qc, ' = 0'

    disc = qb**2 - 4.0_dp * qa * qc
    if (disc < 0.0_dp) then
        print '(a)', 'No real stationary points.'
        stop
    end if
    do k = -1, 1, 2
        s = (-qb + k * sqrt(disc)) / (2.0_dp * qa)
        xs = x(1) + s * h
        ys = d(1,1) + s*d(1,2) + s*(s - 1.0_dp)/2.0_dp*d(1,3) &
           + s*(s - 1.0_dp)*(s - 2.0_dp)/6.0_dp*d(1,4)
        curv = d(1, 3) + (s - 1.0_dp) * d(1, 4)
        if (curv < 0.0_dp) then
            print '(a, f8.4, a, f8.4, a)', '  x = ', xs, '   y = ', ys, '   -> maximum'
        else if (curv > 0.0_dp) then
            print '(a, f8.4, a, f8.4, a)', '  x = ', xs, '   y = ', ys, '   -> minimum'
        else
            print '(a, f8.4, a, f8.4, a)', '  x = ', xs, '   y = ', ys, '   -> inflection'
        end if
    end do
end program maxima_minima_tabulated
