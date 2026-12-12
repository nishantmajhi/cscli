! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - 1.1 Errors in Numerical Calculations
! Shows absolute, relative and percentage error, rounding vs chopping,
! machine epsilon and how errors propagate through +, -, * and /.
! Build: gfortran -Wall -std=f2008 error_analysis.f90 -o error_analysis
! Run:   ./error_analysis        (no input; sample values are built in)
program error_analysis
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp), parameter :: pi = 3.14159265358979323846_dp
    real(dp) :: approx(4), x, y, ex, ey, eps
    integer :: i

    ! Approximations of pi that students commonly use
    approx = [3.0_dp, 3.14_dp, 22.0_dp/7.0_dp, 355.0_dp/113.0_dp]

    print '(a)', 'Errors in approximations of pi (true value 3.14159265358979)'
    print '(a)', '   Approximation    Absolute error    Relative error    Percent error'
    do i = 1, size(approx)
        print '(f16.10, 3es18.6)', approx(i), abs_err(pi, approx(i)), &
              rel_err(pi, approx(i)), 100.0_dp * rel_err(pi, approx(i))
    end do

    ! Rounding and chopping to n significant digits
    print '(/a)', 'Rounding vs chopping of pi to n significant digits'
    print '(a)', '   n      Rounded          Chopped      Round error    Chop error'
    do i = 2, 6
        print '(i4, 2f14.8, 2es14.4)', i, round_sig(pi, i), chop_sig(pi, i), &
              abs_err(pi, round_sig(pi, i)), abs_err(pi, chop_sig(pi, i))
    end do

    ! Machine epsilon: smallest eps with 1 + eps > 1
    eps = 1.0_dp
    do while (1.0_dp + eps / 2.0_dp > 1.0_dp)
        eps = eps / 2.0_dp
    end do
    print '(/a, es12.4, a, es12.4, a)', 'Machine epsilon (computed) = ', eps, &
          '   (intrinsic epsilon() = ', epsilon(1.0_dp), ')'

    ! Propagation of errors: x and y carry absolute errors ex and ey
    x = 2.35_dp;  ex = 0.005_dp
    y = 1.27_dp;  ey = 0.005_dp
    print '(/a)', 'Propagation of errors for x = 2.35 +/- 0.005, y = 1.27 +/- 0.005'
    print '(a, f8.4, a, f8.4)', '  x + y = ', x + y, '   max abs error = ', ex + ey
    print '(a, f8.4, a, f8.4)', '  x - y = ', x - y, '   max abs error = ', ex + ey
    print '(a, f8.4, a, f8.4)', '  x * y = ', x * y, '   max rel error = ', ex/x + ey/y
    print '(a, f8.4, a, f8.4)', '  x / y = ', x / y, '   max rel error = ', ex/x + ey/y

    ! Subtractive cancellation: (1 - cos t) for small t, single precision
    print '(/a)', 'Loss of significance: 1 - cos(t) vs 2 sin^2(t/2) in single precision'
    print '(a)', '        t        1-cos(t)       2sin^2(t/2)'
    do i = 1, 4
        print '(es10.1, 2es16.7)', 10.0**(-i), 1.0 - cos(10.0**(-i)), &
              2.0 * sin(10.0**(-i) / 2.0)**2
    end do

contains

    real(dp) function abs_err(true_val, approx_val)
        real(dp), intent(in) :: true_val, approx_val
        abs_err = abs(true_val - approx_val)
    end function abs_err

    real(dp) function rel_err(true_val, approx_val)
        real(dp), intent(in) :: true_val, approx_val
        rel_err = abs(true_val - approx_val) / abs(true_val)
    end function rel_err

    ! Round v to n significant digits
    real(dp) function round_sig(v, n)
        real(dp), intent(in) :: v
        integer, intent(in) :: n
        real(dp) :: scale
        scale = 10.0_dp ** (n - 1 - floor(log10(abs(v))))
        round_sig = anint(v * scale) / scale
    end function round_sig

    ! Chop (truncate) v to n significant digits
    real(dp) function chop_sig(v, n)
        real(dp), intent(in) :: v
        integer, intent(in) :: n
        real(dp) :: scale
        scale = 10.0_dp ** (n - 1 - floor(log10(abs(v))))
        chop_sig = aint(v * scale) / scale
    end function chop_sig

end program error_analysis
