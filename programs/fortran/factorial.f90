! Course: CSC212 Numerical Method
! Lab: getting started in Fortran - input, a counted DO loop and 64-bit integers
! Iterative factorial: reads n, multiplies n x (n-1) x ... x 2 in a DO loop
! with a step of -1 and prints the result. integer(kind=8) holds up to 20!.
! Build: gfortran -Wall -std=f2008 factorial.f90 -o factorial
! Run:   ./factorial      (reads n from standard input)
program factorial
    implicit none
    integer :: num, i
    integer(kind=8) :: prod     ! not "product": that is an intrinsic function

    print '(a)', 'Enter a number:'
    read *, num

    if (num < 0) then
        print '(a)', "Factorial of negative number can't be calculated!"
        stop
    end if

    prod = 1
    do i = num, 2, -1
        prod = prod * i
    end do

    print '(a, i0, a, i0)', 'Factorial of ', num, ' = ', prod
end program factorial
