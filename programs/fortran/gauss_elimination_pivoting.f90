! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.1 Gaussian elimination with partial pivoting
! Forward elimination (swapping in the row with the largest pivot each column)
! reduces [A|b] to upper triangular form; back substitution gives x.
! Build: gfortran -Wall -std=f2008 gauss_elimination_pivoting.f90 -o gauss_elimination_pivoting
! Run:   ./gauss_elimination_pivoting      (sample 3x3 system, solution 2, 3, -1)
program gauss_elimination_pivoting
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n + 1), x(n), row(n + 1), factor
    integer :: i, k, p

    ! Augmented matrix [A | b] for
    !    2x +  y -  z =   8
    !   -3x -  y + 2z = -11
    !   -2x +  y + 2z =  -3
    a(1, :) = [ 2.0_dp,  1.0_dp, -1.0_dp,   8.0_dp]
    a(2, :) = [-3.0_dp, -1.0_dp,  2.0_dp, -11.0_dp]
    a(3, :) = [-2.0_dp,  1.0_dp,  2.0_dp,  -3.0_dp]

    call show('Initial augmented matrix')
    do k = 1, n - 1
        ! Partial pivoting: largest |a(i,k)| for i >= k becomes the pivot
        p = maxloc(abs(a(k:n, k)), 1) + k - 1
        if (abs(a(p, k)) < 1.0e-12_dp) error stop 'Matrix is singular'
        if (p /= k) then
            row = a(k, :);  a(k, :) = a(p, :);  a(p, :) = row
            print '(/a, i1, a, i1)', 'Swap row ', k, ' with row ', p
        end if
        do i = k + 1, n
            factor = a(i, k) / a(k, k)
            a(i, k:) = a(i, k:) - factor * a(k, k:)
        end do
        print '(/a, i1)', 'After eliminating column ', k
        call show('')
    end do

    ! Back substitution
    do i = n, 1, -1
        x(i) = (a(i, n + 1) - dot_product(a(i, i + 1:n), x(i + 1:n))) / a(i, i)
    end do

    print '(/a)', 'Solution:'
    do i = 1, n
        print '(a, i1, a, f12.6)', '  x', i, ' = ', x(i)
    end do

contains

    subroutine show(title)
        character(len=*), intent(in) :: title
        integer :: r
        if (len(title) > 0) print '(a)', title
        do r = 1, n
            print '(3f11.4, a, f11.4)', a(r, 1:n), '  |', a(r, n + 1)
        end do
    end subroutine show

end program gauss_elimination_pivoting
