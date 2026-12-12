! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - 1.2 Newton's method and convergence
! x(n+1) = x(n) - f(x(n)) / f'(x(n)). The ratio e(n+1)/e(n)^2 column shows the
! quadratic convergence (it settles to |f''/(2f')| at the root).
! Build: gfortran -Wall -std=f2008 newton_raphson_method.f90 -o newton_raphson_method
! Run:   ./newton_raphson_method      (sample f(x) = x^2 - 2, x0 = 1, finds sqrt(2))
program newton_raphson_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: x, x_new, tol, root, e_old, e_new
    integer :: iter

    x = 1.0_dp;  tol = 1.0e-12_dp
    root = sqrt(2.0_dp)          ! known only to show the error column

    print '(a)', 'Newton-Raphson method for f(x) = x^2 - 2, x0 = 1'
    print '(a)', ' iter        x(n)                 f(x(n))        error       e(n)/e(n-1)^2'
    e_old = abs(x - root)
    print '(i4, f22.16, 2es14.4)', 0, x, f(x), e_old
    do iter = 1, 50
        if (df(x) == 0.0_dp) then
            print '(a)', 'Derivative is zero: Newton step undefined.'
            stop
        end if
        x_new = x - f(x) / df(x)
        e_new = abs(x_new - root)
        if (e_old > 0.0_dp .and. e_new > 0.0_dp) then
            print '(i4, f22.16, 3es14.4)', iter, x_new, f(x_new), e_new, e_new / e_old**2
        else
            print '(i4, f22.16, 2es14.4)', iter, x_new, f(x_new), e_new
        end if
        if (abs(x_new - x) < tol) exit
        x = x_new;  e_old = e_new
    end do

    print '(/a, f20.16)', 'Root = ', x_new

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = x**2 - 2.0_dp
    end function f

    real(dp) function df(x)
        real(dp), intent(in) :: x
        df = 2.0_dp * x
    end function df

end program newton_raphson_method
