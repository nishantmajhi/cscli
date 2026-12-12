;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 5.2: Statistical-based Learning - Naive Bayes classifier
;;;; Trained on the classic "play tennis" data. For a new day it computes
;;;; P(class) * product of P(attribute value | class) with Laplace smoothing,
;;;; normalises, and predicts the more probable class.
;;;; Run: sbcl --script ai_naive_bayes.lisp

(defparameter *attributes* '(outlook temperature humidity wind))
(defparameter *data*
  '((sunny hot high weak no)        (sunny hot high strong no)
    (overcast hot high weak yes)    (rain mild high weak yes)
    (rain cool normal weak yes)     (rain cool normal strong no)
    (overcast cool normal strong yes) (sunny mild high weak no)
    (sunny cool normal weak yes)    (rain mild normal weak yes)
    (sunny mild normal strong yes)  (overcast mild high strong yes)
    (overcast hot normal weak yes)  (rain mild high strong no)))

(defun label (row) (car (last row)))
(defun classes () (remove-duplicates (mapcar #'label *data*)))
(defun values-of (i) (remove-duplicates (mapcar (lambda (r) (nth i r)) *data*)))

(defun prior (c) (/ (count c *data* :key #'label) (length *data*)))

(defun likelihood (i v c)
  "P(attribute i = v | class c) with Laplace (add-one) smoothing."
  (let* ((rows (remove-if-not (lambda (r) (eq (label r) c)) *data*))
         (n (count v rows :key (lambda (r) (nth i r)))))
    (/ (+ n 1) (+ (length rows) (length (values-of i))))))

(defun classify (x &optional verbose)
  (let* ((scores (loop for c in (classes)
                       collect (cons c (* (prior c)
                                          (loop with p = 1 for v in x for i from 0
                                                do (setf p (* p (likelihood i v c)))
                                                finally (return p))))))
         (total (reduce #'+ scores :key #'cdr)))
    (when verbose
      (dolist (s scores)
        (format t "    P(~a) x likelihoods = ~,5f  -> posterior ~,3f~%" (car s) (cdr s) (/ (cdr s) total))))
    (car (first (sort (copy-list scores) #'> :key #'cdr)))))

(format t "Priors: ~{~a ~}~%" (mapcar (lambda (c) (format nil "P(~a)=~a" c (prior c))) (classes)))
(format t "Example likelihood P(outlook=sunny | no) = ~a~%~%" (likelihood 0 'sunny 'no))
(dolist (x '((sunny cool high strong) (overcast mild normal weak) (rain hot high weak)))
  (format t "New day ~a~%" (mapcar #'list *attributes* x))
  (format t "  => play tennis? ~a~%" (classify x t)))
;; training-set accuracy
(format t "~%Accuracy on the training data: ~a/~a~%"
        (count-if (lambda (r) (eq (classify (butlast r)) (label r))) *data*) (length *data*))
