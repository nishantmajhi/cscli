! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.1 Gauss-Jordan method
! Eliminates above AND below each pivot (with partial pivoting) and scales the
! pivot row to 1, so [A|b] becomes [I|x] and no back substitution is needed.
! Build: gfortran -Wall -std=f2008 gauss_jordan_method.f90 -o gauss_jordan_method
! Run:   ./gauss_jordan_method      (sample 3x3 system, solution 1, 3, 5)
program gauss_jordan_method
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n + 1), row(n + 1)
    integer :: i, k, p

    !   x +  y +  z =  9
    !  2x - 3y + 4z = 13
    !  3x + 4y + 5z = 40
    a(1, :) = [1.0_dp,  1.0_dp, 1.0_dp,  9.0_dp]
    a(2, :) = [2.0_dp, -3.0_dp, 4.0_dp, 13.0_dp]
    a(3, :) = [3.0_dp,  4.0_dp, 5.0_dp, 40.0_dp]

    do k = 1, n
        p = maxloc(abs(a(k:n, k)), 1) + k - 1
        if (abs(a(p, k)) < 1.0e-12_dp) error stop 'Matrix is singular'
        if (p /= k) then
            row = a(k, :);  a(k, :) = a(p, :);  a(p, :) = row
        end if
        a(k, :) = a(k, :) / a(k, k)            ! make the pivot 1
        do i = 1, n
            if (i /= k) a(i, :) = a(i, :) - a(i, k) * a(k, :)
        end do
        print '(/a, i1)', 'After step ', k
        do i = 1, n
            print '(3f11.4, a, f11.4)', a(i, 1:n), '  |', a(i, n + 1)
        end do
    end do

    print '(/a)', 'Solution (last column of [I | x]):'
    do i = 1, n
        print '(a, i1, a, f12.6)', '  x', i, ' = ', a(i, n + 1)
    end do
end program gauss_jordan_method
