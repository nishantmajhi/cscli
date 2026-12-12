! Course: CSC212 Numerical Method
! Unit 5: Solution of Ordinary Differential Equations - 5.1 Picard's method
! Successive approximations y_(k+1)(x) = y0 + integral_0^x f(t, y_k(t)) dt.
! For y' = x + y the iterates are polynomials, so they are stored as arrays of
! coefficients and integrated term by term.
! Build: gfortran -Wall -std=f2008 picard_method.f90 -o picard_method
! Run:   ./picard_method      (y' = x + y, y(0) = 1; exact 2e^x - x - 1)
program picard_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: maxdeg = 12
    real(dp) :: c(0:maxdeg), f(0:maxdeg), xv
    integer :: k, j

    c = 0.0_dp
    c(0) = 1.0_dp                    ! y_0(x) = 1

    print '(a)', 'Picard iterates for y'' = x + y, y(0) = 1'
    do k = 1, 5
        f = c                        ! f(t, y_k) = t + y_k(t)
        f(1) = f(1) + 1.0_dp
        c = 0.0_dp
        c(0) = 1.0_dp
        do j = 0, maxdeg - 1
            c(j + 1) = f(j) / (j + 1)    ! integrate t^j -> t^(j+1)/(j+1)
        end do
        write (*, '(a, i1, a)', advance='no') 'y', k, '(x) = 1'
        do j = 1, k + 1
            if (c(j) /= 0.0_dp) write (*, '(a, f8.6, a, i0)', advance='no') ' + ', c(j), ' x^', j
        end do
        print *
    end do

    print '(/a)', 'Value of y5(x) compared with the exact solution'
    print '(a)', '    x       y5(x)          exact         error'
    do j = 1, 5
        xv = 0.1_dp * j
        print '(f6.2, 2f14.8, es12.3)', xv, poly(xv), 2.0_dp*exp(xv) - xv - 1.0_dp, &
              abs(poly(xv) - (2.0_dp*exp(xv) - xv - 1.0_dp))
    end do

contains

    real(dp) function poly(t)
        real(dp), intent(in) :: t
        integer :: i
        poly = 0.0_dp
        do i = maxdeg, 0, -1
            poly = poly * t + c(i)
        end do
    end function poly

end program picard_method
