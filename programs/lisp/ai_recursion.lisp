;;;; Course: CSC266 Artificial Intelligence
;;;; Lab: Recursion in LISP
;;;; Recursive list and number functions written from first principles:
;;;; factorial, Fibonacci, own length/member/reverse/append, flatten,
;;;; count atoms in a tree, power set, permutations and Tower of Hanoi.
;;;; Run: sbcl --script ai_recursion.lisp

(defun fact (n) (if (<= n 1) 1 (* n (fact (- n 1)))))

(defun fib (n) (if (< n 2) n (+ (fib (- n 1)) (fib (- n 2)))))

;; Tail recursion with an accumulator
(defun fact-acc (n &optional (acc 1)) (if (<= n 1) acc (fact-acc (- n 1) (* n acc))))

(defun my-length (l) (if (null l) 0 (+ 1 (my-length (cdr l)))))
(defun my-member (x l) (cond ((null l) nil) ((equal x (car l)) l) (t (my-member x (cdr l)))))
(defun my-append (a b) (if (null a) b (cons (car a) (my-append (cdr a) b))))
(defun my-reverse (l &optional acc) (if (null l) acc (my-reverse (cdr l) (cons (car l) acc))))

;; Tree recursion: recurse on both CAR and CDR
(defun flatten (tree)
  (cond ((null tree) nil)
        ((atom tree) (list tree))
        (t (append (flatten (car tree)) (flatten (cdr tree))))))
(defun count-atoms (tree)
  (cond ((null tree) 0) ((atom tree) 1)
        (t (+ (count-atoms (car tree)) (count-atoms (cdr tree))))))
(defun depth (tree)
  (if (atom tree) 0 (max (1+ (depth (car tree))) (depth (cdr tree)))))

(defun power-set (s)
  (if (null s) '(())
      (let ((rest (power-set (cdr s))))
        (append rest (mapcar (lambda (x) (cons (car s) x)) rest)))))

(defun permutations (l)
  (if (null l) '(())
      (mapcan (lambda (x)
                (mapcar (lambda (p) (cons x p)) (permutations (remove x l :count 1))))
              l)))

(defun hanoi (n from to via)
  (when (> n 0)
    (hanoi (- n 1) from via to)
    (format t "  move disc ~a from ~a to ~a~%" n from to)
    (hanoi (- n 1) via to from)))

(format t "fact 20          = ~a~%" (fact 20))
(format t "fact-acc 30      = ~a~%" (fact-acc 30))
(format t "fib 0..15        = ~a~%" (loop for i from 0 to 15 collect (fib i)))
(format t "my-length        = ~a~%" (my-length '(a b c d)))
(format t "my-member c      = ~a~%" (my-member 'c '(a b c d)))
(format t "my-append        = ~a~%" (my-append '(1 2) '(3 4)))
(format t "my-reverse       = ~a~%" (my-reverse '(1 2 3 4)))
(format t "flatten          = ~a~%" (flatten '(a (b (c d)) ((e)) f)))
(format t "count-atoms      = ~a~%" (count-atoms '(a (b (c d)) ((e)) f)))
(format t "depth            = ~a~%" (depth '(a (b (c d)) ((e)) f)))
(format t "power-set (a b c)= ~a~%" (power-set '(a b c)))
(format t "permutations     = ~a~%" (permutations '(1 2 3)))
(format t "Tower of Hanoi, 3 discs:~%")
(hanoi 3 'a 'c 'b)
