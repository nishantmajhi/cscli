! Course: CSC212 Numerical Method
! Unit 2: Interpolation and Regression - 2.1 Cubic spline interpolation
! Natural cubic spline (S'' = 0 at both ends). Solves the tridiagonal system
!   h(i-1) M(i-1) + 2(h(i-1)+h(i)) M(i) + h(i) M(i+1) = 6 (slope(i) - slope(i-1))
! for the second derivatives M, then evaluates the piecewise cubic.
! Build: gfortran -Wall -std=f2008 cubic_spline_interpolation.f90 -o cubic_spline_interpolation
! Run:   ./cubic_spline_interpolation      (sample points (1,2) (2,3) (3,5) (4,4))
program cubic_spline_interpolation
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 4
    real(dp) :: x(n), y(n), h(n - 1), m(n), sub(n), dia(n), sup(n), rhs(n), w
    real(dp) :: xp
    integer :: i, k

    x = [1.0_dp, 2.0_dp, 3.0_dp, 4.0_dp]
    y = [2.0_dp, 3.0_dp, 5.0_dp, 4.0_dp]
    h = x(2:n) - x(1:n - 1)

    ! Natural end conditions: M(1) = M(n) = 0; unknowns are M(2..n-1)
    m = 0.0_dp
    do i = 2, n - 1
        sub(i) = h(i - 1)
        dia(i) = 2.0_dp * (h(i - 1) + h(i))
        sup(i) = h(i)
        rhs(i) = 6.0_dp * ((y(i + 1) - y(i)) / h(i) - (y(i) - y(i - 1)) / h(i - 1))
    end do

    ! Thomas algorithm (tridiagonal Gaussian elimination)
    do i = 3, n - 1
        w = sub(i) / dia(i - 1)
        dia(i) = dia(i) - w * sup(i - 1)
        rhs(i) = rhs(i) - w * rhs(i - 1)
    end do
    m(n - 1) = rhs(n - 1) / dia(n - 1)
    do i = n - 2, 2, -1
        m(i) = (rhs(i) - sup(i) * m(i + 1)) / dia(i)
    end do

    print '(a)', 'Second derivatives M(i) at the knots:'
    do i = 1, n
        print '(a, f5.2, a, f10.5)', '  x = ', x(i), '   M = ', m(i)
    end do

    print '(/a)', 'Spline values'
    print '(a)', '     x       S(x)     interval'
    do k = 0, 12
        xp = 1.0_dp + 0.25_dp * k
        i = min(int(xp - x(1)) + 1, n - 1)       ! index of the interval (unit spacing here)
        print '(f7.2, f11.5, i7)', xp, spline(i, xp), i
    end do

contains

    ! Cubic on [x(i), x(i+1)] written with the second derivatives M
    real(dp) function spline(i, t)
        integer, intent(in) :: i
        real(dp), intent(in) :: t
        real(dp) :: a, b
        a = x(i + 1) - t
        b = t - x(i)
        spline = m(i) * a**3 / (6.0_dp * h(i)) + m(i + 1) * b**3 / (6.0_dp * h(i)) &
               + (y(i) / h(i) - m(i) * h(i) / 6.0_dp) * a &
               + (y(i + 1) / h(i) - m(i + 1) * h(i) / 6.0_dp) * b
    end function spline

end program cubic_spline_interpolation
