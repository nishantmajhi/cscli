;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 5.4: Hebbian Learning ("cells that fire together wire together")
;;;; A Hebb net with bipolar (+1/-1) inputs and targets learns the AND
;;;; function in one pass using  w <- w + x * t,  b <- b + t. A second
;;;; example stores two patterns in an associative memory and recalls them
;;;; from noisy inputs.
;;;; Run: sbcl --script ai_hebbian_learning.lisp

(defun sign (x) (if (>= x 0) 1 -1))

;;; Part 1: Hebb rule for bipolar AND
(let ((w (list 0 0)) (b 0)
      (data '(((1 1) 1) ((1 -1) -1) ((-1 1) -1) ((-1 -1) -1))))
  (format t "Hebb net learning bipolar AND:~%")
  (dolist (d data)
    (destructuring-bind (x tg) d
      (setf w (mapcar (lambda (wi xi) (+ wi (* xi tg))) w x)
            b (+ b tg))
      (format t "  input ~a target ~2d -> weights ~a bias ~a~%" x tg w b)))
  (format t "Test:~%")
  (dolist (d data)
    (let ((y (sign (+ b (reduce #'+ (mapcar #'* w (first d)))))))
      (format t "  ~a -> ~2d (target ~2d)~%" (first d) y (second d)))))

;;; Part 2: auto-associative memory, W = sum of outer products p p^T (zero diagonal)
(defparameter *patterns* '((1 1 1 -1 -1 -1) (-1 -1 1 1 1 -1)))
(defun outer-sum (ps n)
  (let ((w (make-array (list n n) :initial-element 0)))
    (dolist (p ps w)
      (dotimes (i n) (dotimes (j n)
        (unless (= i j) (incf (aref w i j) (* (nth i p) (nth j p)))))))))
(defun recall (w x n)
  (loop for i below n collect (sign (loop for j below n sum (* (aref w i j) (nth j x))))))

(let* ((n 6) (w (outer-sum *patterns* n)))
  (format t "~%Associative memory storing ~a~%" *patterns*)
  (dolist (probe '((1 1 1 -1 -1 -1) (1 -1 1 -1 -1 -1) (-1 -1 1 1 -1 -1)))
    (format t "  probe ~a -> recalled ~a~%" probe (recall w probe n))))
