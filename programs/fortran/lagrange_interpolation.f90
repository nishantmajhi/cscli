! Course: CSC212 Numerical Method
! Unit 2: Interpolation and Regression - 2.1 Lagrange's Interpolation
! P(x) = sum y_i * L_i(x), L_i(x) = prod_{j/=i} (x - x_j)/(x_i - x_j).
! Prints each basis value L_i(xp) and the interpolated (and extrapolated) value.
! Build: gfortran -Wall -std=f2008 lagrange_interpolation.f90 -o lagrange_interpolation
! Run:   ./lagrange_interpolation      (sample table of f(x) = ln x)
program lagrange_interpolation
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 4
    real(dp) :: x(n), y(n), xp, lval, sum_p
    real(dp), parameter :: test_x(4) = [3.5_dp, 4.5_dp, 6.0_dp, 8.0_dp]
    integer :: i, j

    x = [2.0_dp, 2.5_dp, 3.0_dp, 4.0_dp]
    y = log(x)
    xp = 2.7_dp

    print '(a)', 'Data points (y = ln x):'
    do i = 1, n
        print '(a, f6.2, a, f10.6)', '  x = ', x(i), '   y = ', y(i)
    end do

    print '(/a, f5.2)', 'Lagrange basis polynomials at x = ', xp
    sum_p = 0.0_dp
    do i = 1, n
        lval = 1.0_dp
        do j = 1, n
            if (j /= i) lval = lval * (xp - x(j)) / (x(i) - x(j))
        end do
        print '(a, i1, a, f12.8, a, f12.8)', '  L', i - 1, '(x) = ', lval, &
              '   y*L = ', y(i) * lval
        sum_p = sum_p + y(i) * lval
    end do
    print '(a, f12.8, a, f12.8, a, es10.2)', 'P(2.7) = ', sum_p, '   ln(2.7) = ', &
          log(xp), '   error = ', abs(sum_p - log(xp))

    ! Extrapolation (outside [2, 4]) is much less reliable
    print '(/a)', 'Interpolation vs extrapolation:'
    print '(a)', '     x        P(x)        ln(x)       error'
    do i = 1, 4
        xp = test_x(i)
        print '(f7.2, 2f12.6, es12.3)', xp, lagrange(xp), log(xp), abs(lagrange(xp) - log(xp))
    end do

contains

    real(dp) function lagrange(t)
        real(dp), intent(in) :: t
        real(dp) :: l
        integer :: a, b
        lagrange = 0.0_dp
        do a = 1, n
            l = 1.0_dp
            do b = 1, n
                if (b /= a) l = l * (t - x(b)) / (x(a) - x(b))
            end do
            lagrange = lagrange + y(a) * l
        end do
    end function lagrange

end program lagrange_interpolation
