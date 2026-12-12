! Course: CSC212 Numerical Method
! Unit 3: Numerical Differentiation and Integration - 3.1 Differentiating tabulated functions
! Uses Newton's forward difference formula at the start of the table and the
! backward difference formula at the end to get dy/dx and d2y/dx2:
!   y'(x0)  = (1/h)  [D y0 - D2 y0/2 + D3 y0/3 - D4 y0/4 + ...]
!   y''(x0) = (1/h2) [D2 y0 - D3 y0 + 11/12 D4 y0 - ...]
!   y'(xn)  = (1/h)  [V yn + V2 yn/2 + V3 yn/3 + V4 yn/4 + ...]
!   y''(xn) = (1/h2) [V2 yn + V3 yn + 11/12 V4 yn + ...]
! Build: gfortran -Wall -std=f2008 differentiation_tabulated.f90 -o differentiation_tabulated
! Run:   ./differentiation_tabulated      (sample table of y = e^x, x = 1.0 .. 1.6)
program differentiation_tabulated
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 7
    real(dp) :: x(n), d(n, n), h, d1, d2
    integer :: i, j

    do i = 1, n
        x(i) = 1.0_dp + 0.1_dp * (i - 1)
    end do
    d(:, 1) = exp(x)
    h = 0.1_dp

    ! Forward difference table: d(i, j+1) = D^j y(i)
    do j = 2, n
        do i = 1, n - j + 1
            d(i, j) = d(i + 1, j - 1) - d(i, j - 1)
        end do
    end do

    print '(a)', 'Forward difference table for y = e^x'
    print '(a)', '   x        y           Dy          D2y         D3y         D4y'
    do i = 1, n
        print '(f5.2, 5f12.6)', x(i), d(i, 1:min(5, n - i + 1))
    end do

    ! At x0 (start of table) use forward differences
    d1 = (d(1,2) - d(1,3)/2.0_dp + d(1,4)/3.0_dp - d(1,5)/4.0_dp + d(1,6)/5.0_dp) / h
    d2 = (d(1,3) - d(1,4) + 11.0_dp/12.0_dp*d(1,5) - 5.0_dp/6.0_dp*d(1,6)) / h**2
    print '(/a, f4.1)', 'At x = ', x(1)
    print '(a, f12.7, a, f12.7)', '  dy/dx   = ', d1, '   exact = ', exp(x(1))
    print '(a, f12.7, a, f12.7)', '  d2y/dx2 = ', d2, '   exact = ', exp(x(1))

    ! At xn (end of table) use backward differences:
    ! V^k y(n) is the same number as D^k y(n-k), i.e. d(n-k, k+1)
    d1 = (bk(1) + bk(2)/2.0_dp + bk(3)/3.0_dp + bk(4)/4.0_dp + bk(5)/5.0_dp) / h
    d2 = (bk(2) + bk(3) + 11.0_dp/12.0_dp*bk(4) + 5.0_dp/6.0_dp*bk(5)) / h**2
    print '(/a, f4.1)', 'At x = ', x(n)
    print '(a, f12.7, a, f12.7)', '  dy/dx   = ', d1, '   exact = ', exp(x(n))
    print '(a, f12.7, a, f12.7)', '  d2y/dx2 = ', d2, '   exact = ', exp(x(n))

contains

    ! k-th backward difference at the last point
    real(dp) function bk(k)
        integer, intent(in) :: k
        bk = d(n - k, k + 1)
    end function bk

end program differentiation_tabulated
