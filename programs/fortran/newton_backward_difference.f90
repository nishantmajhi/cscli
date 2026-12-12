! Course: CSC212 Numerical Method
! Unit 2: Interpolation and Regression - 2.1 Newton's backward difference interpolation
! For equally spaced x, with s = (x - xn)/h:
!   P(x) = yn + s V yn + s(s+1)/2! V^2 yn + s(s+1)(s+2)/3! V^3 yn + ...
! Best for points near the end of the table.
! Build: gfortran -Wall -std=f2008 newton_backward_difference.f90 -o newton_backward_difference
! Run:   ./newton_backward_difference      (sample: population table, find year 1925)
program newton_backward_difference
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 5
    real(dp) :: x(n), diff(n, n), xp, h, s, term, p
    integer :: i, j

    x = [1891.0_dp, 1901.0_dp, 1911.0_dp, 1921.0_dp, 1931.0_dp]
    diff = 0.0_dp
    diff(:, 1) = [46.0_dp, 66.0_dp, 81.0_dp, 93.0_dp, 101.0_dp]
    h = x(2) - x(1)

    ! diff(i, j) holds the (j-1)th backward difference at x(i)
    do j = 2, n
        do i = n, j, -1
            diff(i, j) = diff(i, j - 1) - diff(i - 1, j - 1)
        end do
    end do

    print '(a)', 'Backward difference table'
    print '(a)', '    x         y        Vy       V2y       V3y       V4y'
    do i = 1, n
        print '(i6, 2x, 5f10.2)', nint(x(i)), diff(i, 1:i)
    end do

    xp = 1925.0_dp
    s = (xp - x(n)) / h
    p = diff(n, 1)
    term = 1.0_dp
    do j = 1, n - 1
        term = term * (s + (j - 1)) / j       ! s(s+1)...(s+j-1)/j!
        p = p + term * diff(n, j + 1)
    end do
    print '(/a, f6.3)', 's = (x - xn)/h = ', s
    print '(a, i4, a, f10.4, a)', 'Population in ', nint(xp), ' = ', p, ' thousand'
end program newton_backward_difference
