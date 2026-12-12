! Course: CSC212 Numerical Method
! Unit 5: Solution of Ordinary Differential Equations - 5.1 Taylor series method
! For y' = x + y the higher derivatives follow by differentiating the equation:
!   y'' = 1 + y',  y''' = y'',  y'''' = y'''.
! Each step uses y(x+h) = y + h y' + h^2/2! y'' + h^3/3! y''' + h^4/4! y''''.
! Build: gfortran -Wall -std=f2008 taylor_series_ode.f90 -o taylor_series_ode
! Run:   ./taylor_series_ode      (y' = x + y, y(0) = 1, h = 0.1, exact 2e^x - x - 1)
program taylor_series_ode
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, y, h, d1, d2, d3, d4
    integer :: i

    x = 0.0_dp;  y = 1.0_dp;  h = 0.1_dp

    print '(a)', 'Taylor series method (4th order) for y'' = x + y, y(0) = 1'
    print '(a)', '    x        y''         y''''        y(x)          exact         error'
    print '(f6.2, 24x, 2f14.8)', x, y, exact(x)
    do i = 1, 5
        d1 = x + y
        d2 = 1.0_dp + d1
        d3 = d2
        d4 = d3
        y = y + h*d1 + h**2/2.0_dp*d2 + h**3/6.0_dp*d3 + h**4/24.0_dp*d4
        x = x + h
        print '(f6.2, 2f12.6, 2f14.8, es12.3)', x, d1, d2, y, exact(x), abs(y - exact(x))
    end do
    print '(a)', '(y'' and y'''' are the values at the start of each step.)'

contains

    real(dp) function exact(t)
        real(dp), intent(in) :: t
        exact = 2.0_dp * exp(t) - t - 1.0_dp
    end function exact

end program taylor_series_ode
