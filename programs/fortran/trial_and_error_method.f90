! Course: CSC212 Numerical Method
! Unit 1: Solution of Nonlinear Equations - 1.2 Trial and Error method
! Incremental search: step along x and report every sub-interval where f(x)
! changes sign, then refine each bracket by repeating with a smaller step.
! Build: gfortran -Wall -std=f2008 trial_and_error_method.f90 -o trial_and_error_method
! Run:   ./trial_and_error_method      (sample f(x) = x^3 - 6x^2 + 11x - 6.1)
program trial_and_error_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    real(dp) :: a, b, h, x0, x1
    integer :: k, nfound
    real(dp) :: lo(10), hi(10)

    a = 0.0_dp;  b = 4.0_dp;  h = 0.25_dp
    print '(a)', 'f(x) = x^3 - 6x^2 + 11x - 6.1'
    print '(a, f5.2, a, f5.2, a, f5.2)', 'Scanning [', a, ', ', b, '] with step ', h

    nfound = 0
    x0 = a
    do while (x0 < b - 1.0e-12_dp)
        x1 = x0 + h
        if (f(x0) * f(x1) <= 0.0_dp .and. nfound < size(lo)) then
            nfound = nfound + 1
            lo(nfound) = x0;  hi(nfound) = x1
            print '(a, f6.3, a, f6.3, a)', '  sign change in [', x0, ', ', x1, ']'
        end if
        x0 = x1
    end do

    ! Refine each bracket: shrink the step by 10 each pass (trial and error)
    print '(/a)', 'Refining each bracket by repeated trials (step / 10 each pass)'
    do k = 1, nfound
        call refine(lo(k), hi(k))
    end do

contains

    real(dp) function f(x)
        real(dp), intent(in) :: x
        f = x**3 - 6.0_dp*x**2 + 11.0_dp*x - 6.1_dp
    end function f

    subroutine refine(left, right)
        real(dp), intent(in) :: left, right
        real(dp) :: l, r, step, t
        integer :: pass
        l = left;  r = right
        do pass = 1, 6
            step = (r - l) / 10.0_dp
            t = l
            do while (f(t) * f(t + step) > 0.0_dp)
                t = t + step
            end do
            l = t;  r = t + step
        end do
        print '(a, f6.3, a, f6.3, a, f12.7, a, es10.2)', '  [', left, ',', right, &
              ']  root ~ ', (l + r) / 2.0_dp, '   f = ', f((l + r) / 2.0_dp)
    end subroutine refine

end program trial_and_error_method
