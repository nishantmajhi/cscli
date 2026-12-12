! Course: CSC212 Numerical Method
! Unit 2: Interpolation and Regression - 2.1 Newton's forward difference interpolation
! For equally spaced x, with s = (x - x0)/h:
!   P(x) = y0 + s D y0 + s(s-1)/2! D^2 y0 + s(s-1)(s-2)/3! D^3 y0 + ...
! Best for points near the start of the table.
! Build: gfortran -Wall -std=f2008 newton_forward_difference.f90 -o newton_forward_difference
! Run:   ./newton_forward_difference      (sample: population table, find year 1895)
program newton_forward_difference
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 5
    real(dp) :: x(n), diff(n, n), xp, h, s, term, p
    integer :: i, j

    x = [1891.0_dp, 1901.0_dp, 1911.0_dp, 1921.0_dp, 1931.0_dp]
    diff(:, 1) = [46.0_dp, 66.0_dp, 81.0_dp, 93.0_dp, 101.0_dp]   ! population (thousands)
    h = x(2) - x(1)

    do j = 2, n
        do i = 1, n - j + 1
            diff(i, j) = diff(i + 1, j - 1) - diff(i, j - 1)
        end do
    end do

    print '(a)', 'Forward difference table'
    print '(a)', '    x         y        Dy       D2y       D3y       D4y'
    do i = 1, n
        print '(i6, 2x, 5f10.2)', nint(x(i)), diff(i, 1:n - i + 1)
    end do

    xp = 1895.0_dp
    s = (xp - x(1)) / h
    p = diff(1, 1)
    term = 1.0_dp
    do j = 1, n - 1
        term = term * (s - (j - 1)) / j       ! s(s-1)...(s-j+1)/j!
        p = p + term * diff(1, j + 1)
    end do
    print '(/a, f6.3)', 's = (x - x0)/h = ', s
    print '(a, i4, a, f10.4, a)', 'Population in ', nint(xp), ' = ', p, ' thousand'
end program newton_forward_difference
