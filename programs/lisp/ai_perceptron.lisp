;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 5.4: Learning with Neural Networks - Perceptron learning rule
;;;; A single-layer perceptron with a step activation learns AND and OR
;;;; using w <- w + eta (target - output) x. On XOR it never converges,
;;;; because XOR is not linearly separable.
;;;; Run: sbcl --script ai_perceptron.lisp

(defun step-fn (x) (if (>= x 0) 1 0))

(defun output (w b x) (step-fn (+ b (reduce #'+ (mapcar #'* w x)))))

(defun train (data &key (eta 1/10) (epochs 50) verbose)
  (let ((w (list 0 0)) (b 0))     ; exact rational arithmetic avoids rounding surprises
    (dotimes (e epochs (values w b nil e))
      (let ((errors 0))
        (dolist (d data)
          (destructuring-bind (x target) d
            (let ((err (- target (output w b x))))
              (unless (zerop err)
                (incf errors)
                (setf w (mapcar (lambda (wi xi) (+ wi (* eta err xi))) w x)
                      b (+ b (* eta err)))))))
        (when verbose
          (format t "  epoch ~2d: w = (~{~,2f~^ ~}), b = ~,2f, errors = ~a~%" (1+ e) w b errors))
        (when (zerop errors) (return (values w b t (1+ e))))))))

(defparameter *inputs* '((0 0) (0 1) (1 0) (1 1)))
(defun make-data (fn) (mapcar (lambda (x) (list x (apply fn x))) *inputs*))

(dolist (gate (list (list "AND" (lambda (a b) (if (and (= a 1) (= b 1)) 1 0)))
                    (list "OR"  (lambda (a b) (if (or (= a 1) (= b 1)) 1 0)))
                    (list "XOR" (lambda (a b) (if (/= a b) 1 0)))))
  (destructuring-bind (name fn) gate
    (format t "~%Training on ~a:~%" name)
    (multiple-value-bind (w b ok epochs)
        (train (make-data fn) :verbose (string= name "AND") :epochs (if (string= name "XOR") 100 50))
      (if ok
          (format t "  converged after ~a epochs: w = (~{~,2f~^ ~}), b = ~,2f~%" epochs w b)
          (format t "  did NOT converge in ~a epochs (not linearly separable)~%" epochs))
      (dolist (x *inputs*)
        (format t "    ~a -> ~a (target ~a)~%" x (output w b x) (apply fn x))))))
