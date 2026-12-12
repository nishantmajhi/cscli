! Course: CSC212 Numerical Method
! Unit 4: Solving System of Linear Equations - 4.1 Existence of solutions and properties of matrices
! Reduces A and [A|b] to row echelon form to find det(A), rank(A) and rank([A|b]),
! then classifies the system: unique solution, infinitely many, or none.
! Build: gfortran -Wall -std=f2008 determinant_and_rank.f90 -o determinant_and_rank
! Run:   ./determinant_and_rank      (three built-in 3x3 sample systems)
program determinant_and_rank
    implicit none
    integer, parameter :: dp = kind(1.0d0)
    integer, parameter :: n = 3
    real(dp) :: a(n, n), b(n)

    a = reshape([1.0_dp, 2.0_dp, 3.0_dp,   1.0_dp, -1.0_dp, 1.0_dp,   1.0_dp, 1.0_dp, -1.0_dp], &
                [n, n], order=[2, 1])
    b = [6.0_dp, 2.0_dp, 1.0_dp]
    call classify('System 1', a, b)

    a = reshape([1.0_dp, 2.0_dp, 3.0_dp,   2.0_dp, 4.0_dp, 6.0_dp,   1.0_dp, 1.0_dp, 1.0_dp], &
                [n, n], order=[2, 1])
    b = [6.0_dp, 12.0_dp, 3.0_dp]
    call classify('System 2', a, b)

    b = [6.0_dp, 13.0_dp, 3.0_dp]
    call classify('System 3', a, b)

contains

    ! Row-reduce m (rows x cols) with partial pivoting; return rank and
    ! the determinant (meaningful only for a square matrix)
    subroutine echelon(m, rank, det)
        real(dp), intent(inout) :: m(:, :)
        integer, intent(out) :: rank
        real(dp), intent(out) :: det
        real(dp) :: tmp(size(m, 2))
        integer :: rows, cols, r, c, p, i
        rows = size(m, 1);  cols = size(m, 2)
        rank = 0;  det = 1.0_dp
        r = 1
        do c = 1, cols
            if (r > rows) exit
            p = maxloc(abs(m(r:rows, c)), 1) + r - 1
            if (abs(m(p, c)) < 1.0e-10_dp) then
                det = 0.0_dp            ! no pivot in this column
                cycle
            end if
            if (p /= r) then
                tmp = m(r, :);  m(r, :) = m(p, :);  m(p, :) = tmp
                det = -det              ! a row swap changes the sign
            end if
            det = det * m(r, c)
            do i = r + 1, rows
                m(i, :) = m(i, :) - m(i, c) / m(r, c) * m(r, :)
            end do
            rank = rank + 1
            r = r + 1
        end do
    end subroutine echelon

    subroutine classify(name, am, bv)
        character(len=*), intent(in) :: name
        real(dp), intent(in) :: am(:, :), bv(:)
        real(dp) :: w(size(am, 1), size(am, 2)), aug(size(am, 1), size(am, 2) + 1), det, d2
        integer :: ra, rab, i
        w = am
        aug(:, 1:size(am, 2)) = am
        aug(:, size(am, 2) + 1) = bv
        call echelon(w, ra, det)
        call echelon(aug, rab, d2)
        print '(/a)', name // ':  [A | b]'
        do i = 1, size(am, 1)
            print '(3f8.2, a, f8.2)', am(i, :), '  |', bv(i)
        end do
        print '(a, f10.4, a, i2, a, i2)', '  det(A) = ', det, '   rank(A) = ', ra, &
              '   rank([A|b]) = ', rab
        if (ra /= rab) then
            print '(a)', '  rank(A) < rank([A|b]): inconsistent, NO solution'
        else if (ra == size(am, 2)) then
            print '(a)', '  rank = number of unknowns: UNIQUE solution'
        else
            print '(a)', '  rank < number of unknowns: INFINITELY many solutions'
        end if
    end subroutine classify

end program determinant_and_rank
