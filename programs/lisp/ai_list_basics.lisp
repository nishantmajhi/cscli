;;;; Course: CSC266 Artificial Intelligence
;;;; Lab: LISP basics - atoms, lists, CAR/CDR/CONS, predicates, property
;;;; lists, association lists, LAMBDA, MAPCAR and other higher-order functions.
;;;; Run: sbcl --script ai_list_basics.lisp

(format t "~&--- Building and taking apart lists ---~%")
(defparameter *fruits* '(apple banana cherry date))
(format t "list           : ~a~%" *fruits*)
(format t "car (first)    : ~a~%" (car *fruits*))
(format t "cdr (rest)     : ~a~%" (cdr *fruits*))
(format t "cadr (second)  : ~a~%" (cadr *fruits*))
(format t "cons 'fig      : ~a~%" (cons 'fig *fruits*))
(format t "list 1 2 3     : ~a~%" (list 1 2 3))
(format t "append         : ~a~%" (append '(1 2) '(3 4) '(5)))
(format t "reverse        : ~a~%" (reverse *fruits*))
(format t "length         : ~a~%" (length *fruits*))
(format t "nth 2          : ~a~%" (nth 2 *fruits*))
(format t "last           : ~a~%" (last *fruits*))
(format t "member 'cherry : ~a~%" (member 'cherry *fruits*))
(format t "dotted pair    : ~a~%" (cons 'a 'b))

(format t "~&--- Predicates ---~%")
(format t "(atom 'x) ~a, (listp '(1)) ~a, (null nil) ~a, (numberp 3) ~a~%"
        (atom 'x) (listp '(1)) (null nil) (numberp 3))
(format t "(equal '(1 2) '(1 2)) ~a, (eq 'a 'a) ~a, (eql 1.0 1) ~a~%"
        (equal '(1 2) '(1 2)) (eq 'a 'a) (eql 1.0 1))

(format t "~&--- Functions, lambda and higher-order functions ---~%")
(defun square (x) (* x x))
(format t "mapcar square  : ~a~%" (mapcar #'square '(1 2 3 4 5)))
(format t "mapcar lambda  : ~a~%" (mapcar (lambda (x y) (+ x y)) '(1 2 3) '(10 20 30)))
(format t "remove-if-not  : ~a~%" (remove-if-not #'evenp '(1 2 3 4 5 6)))
(format t "reduce +       : ~a~%" (reduce #'+ '(1 2 3 4 5)))
(format t "apply max      : ~a~%" (apply #'max '(3 9 2 7)))
(format t "funcall        : ~a~%" (funcall #'square 12))
(format t "sort           : ~a~%" (sort (list 5 2 8 1) #'<))

(format t "~&--- Association lists and property lists (simple knowledge bases) ---~%")
(defparameter *capitals* '((nepal . kathmandu) (india . new-delhi) (china . beijing)))
(format t "assoc nepal    : ~a~%" (cdr (assoc 'nepal *capitals*)))
(setf (get 'tweety 'isa) 'canary
      (get 'tweety 'colour) 'yellow)
(format t "tweety isa ~a, colour ~a~%" (get 'tweety 'isa) (get 'tweety 'colour))

(format t "~&--- Code is data ---~%")
(defparameter *expr* '(+ 2 (* 3 4)))
(format t "expression ~a evaluates to ~a~%" *expr* (eval *expr*))

(format t "~&--- Control: let, cond, loop, dolist ---~%")
(let ((marks 72))
  (format t "grade for ~a: ~a~%" marks
          (cond ((>= marks 80) 'distinction) ((>= marks 60) 'first)
                ((>= marks 45) 'second) (t 'fail))))
(format t "squares with loop: ~a~%" (loop for i from 1 to 5 collect (* i i)))
(dolist (f *fruits*) (format t "~a " f))
(terpri)
