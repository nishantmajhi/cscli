;;;; Course: CSC266 Artificial Intelligence
;;;; Lab: Symbolic computation in LISP - symbolic differentiation
;;;; Expressions are prefix lists like (+ (* 3 (^ x 2)) (sin x)). DERIV
;;;; applies the rules of calculus, and SIMPLIFY removes 0s, 1s and folds
;;;; constants so the answer is readable. A classic AI/LISP exercise.
;;;; Run: sbcl --script ai_symbolic_differentiation.lisp

(defun simplify (e)
  (if (atom e) e
      (let ((op (first e)) (args (mapcar #'simplify (rest e))))
        (simplify-op op args))))

(defun simplify-op (op args)
  (let ((a (first args)) (b (second args)))
    (cond
      ;; fold constants
      ((and (every #'numberp args) (member op '(+ - * /))) (apply op args))
      ((eq op '+) (cond ((eql a 0) b) ((eql b 0) a) ((equal a b) (list '* 2 a)) (t (list '+ a b))))
      ((eq op '-) (cond ((null (cdr args)) (if (numberp a) (- a) (list '- a)))
                        ((eql b 0) a) ((equal a b) 0) (t (list '- a b))))
      ((eq op '*) (cond ((or (eql a 0) (eql b 0)) 0) ((eql a 1) b) ((eql b 1) a)
                        ((and (numberp a) (consp b) (eq (first b) '*) (numberp (second b)))
                         (list '* (* a (second b)) (third b)))
                        ((numberp b) (simplify-op '* (list b a)))   ; constant first
                        (t (list '* a b))))
      ((eq op '/) (cond ((eql a 0) 0) ((eql b 1) a) (t (list '/ a b))))
      ((eq op '^) (cond ((eql b 0) 1) ((eql b 1) a) ((and (numberp a) (numberp b)) (expt a b))
                        (t (list '^ a b))))
      (t (cons op args)))))

(defun deriv (e x)
  "Derivative of expression E with respect to variable X."
  (cond
    ((numberp e) 0)
    ((symbolp e) (if (eq e x) 1 0))
    (t (let ((op (first e)) (u (second e)) (v (third e)))
         (case op
           (+ (list '+ (deriv u x) (deriv v x)))
           (- (if v (list '- (deriv u x) (deriv v x)) (list '- (deriv u x))))
           (* (list '+ (list '* u (deriv v x)) (list '* v (deriv u x))))      ; product rule
           (/ (list '/ (list '- (list '* v (deriv u x)) (list '* u (deriv v x)))
                    (list '^ v 2)))                                          ; quotient rule
           (^ (if (numberp v)                                                ; power + chain rule
                  (list '* (list '* v (list '^ u (- v 1))) (deriv u x))
                  (error "only constant exponents supported")))
           (sin (list '* (list 'cos u) (deriv u x)))
           (cos (list '* (list '- (list 'sin u)) (deriv u x)))
           (exp (list '* (list 'exp u) (deriv u x)))
           (log (list '/ (deriv u x) u))
           (t (error "unknown operator ~a" op)))))))

(defun evaluate (e bindings)
  (cond ((numberp e) e)
        ((symbolp e) (cdr (assoc e bindings)))
        (t (let ((args (mapcar (lambda (a) (evaluate a bindings)) (rest e))))
             (case (first e)
               (^ (expt (first args) (second args)))
               (t (apply (first e) args)))))))

(dolist (e '((+ (* 3 (^ x 2)) (* 5 x))
             (* x (sin x))
             (/ 1 x)
             (^ (+ (* 2 x) 1) 3)
             (exp (* 2 x))
             (log (^ x 2))
             (+ (* a x) b)))
  (let ((d (simplify (deriv e 'x))))
    (format t "d/dx ~a~%     = ~a~%" e d)))

(let* ((f '(+ (* 3 (^ x 2)) (* 5 x)))
       (d (simplify (deriv f 'x))))
  (format t "~%Check at x = 2: f'(x) = ~a gives ~a (expected 6*2 + 5 = 17)~%"
          d (evaluate d '((x . 2)))))
