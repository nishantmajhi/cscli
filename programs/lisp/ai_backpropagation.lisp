;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 5.4: Multi-layer feed-forward network and Back-propagation learning
;;;; A 2-2-1 network with sigmoid units learns XOR (which a single
;;;; perceptron cannot). Shows the forward pass, the error terms (deltas)
;;;; and the weight updates of gradient descent.
;;;; Run: sbcl --script ai_backpropagation.lisp

(defvar *seed* 7)
(defun rnd-weight ()
  "Deterministic pseudo-random weight in [-1, 1]."
  (setf *seed* (mod (+ (* *seed* 1103515245) 12345) 2147483648))
  (- (* 2.0 (/ (mod (floor *seed* 65536) 10000) 10000.0)) 1.0))

(defun sigmoid (x) (/ 1.0 (+ 1.0 (exp (- x)))))

(defparameter *nh* 2)
;; hidden weights: one row per hidden unit (w1 w2 bias); output: (v1 v2 bias)
(defparameter *wh* (loop repeat *nh* collect (loop repeat 3 collect (rnd-weight))))
(defparameter *wo* (loop repeat (1+ *nh*) collect (rnd-weight)))

(defparameter *data* '(((0 0) 0) ((0 1) 1) ((1 0) 1) ((1 1) 0)))

(defun forward (x)
  "Return hidden activations and output."
  (let* ((xb (append x '(1)))
         (h (mapcar (lambda (w) (sigmoid (reduce #'+ (mapcar #'* w xb)))) *wh*))
         (o (sigmoid (reduce #'+ (mapcar #'* *wo* (append h '(1)))))))
    (values h o)))

(defun train-step (x target eta)
  (multiple-value-bind (h o) (forward x)
    (let* ((delta-o (* (- target o) o (- 1 o)))              ; output error term
           (delta-h (loop for hj in h for vj in *wo*          ; hidden error terms
                          collect (* hj (- 1 hj) vj delta-o)))
           (xb (append x '(1))) (hb (append h '(1))))
      ;; update output weights then hidden weights
      (setf *wo* (mapcar (lambda (v a) (+ v (* eta delta-o a))) *wo* hb))
      (setf *wh* (mapcar (lambda (w d) (mapcar (lambda (wi xi) (+ wi (* eta d xi))) w xb))
                         *wh* delta-h))
      (expt (- target o) 2))))

(defun total-error () (loop for (x tg) in *data* sum (expt (- tg (nth-value 1 (forward x))) 2)))

(format t "Training a 2-2-1 network on XOR with back-propagation (eta = 0.5)~%")
(loop for epoch from 1 to 20000
      do (dolist (d *data*) (train-step (first d) (second d) 0.5))
      when (or (= epoch 1) (zerop (mod epoch 500)))
        do (format t "  epoch ~5d  sum squared error = ~,5f~%" epoch (total-error))
      until (< (total-error) 0.01))
(format t "~%Results:~%")
(dolist (d *data*)
  (let ((o (nth-value 1 (forward (first d)))))
    (format t "  ~a -> ~,3f  (rounded ~a, target ~a)~%" (first d) o (round o) (second d))))
(format t "Hidden weights: ~{~{~,2f ~}~^| ~}~%Output weights: ~{~,2f ~}~%" *wh* *wo*)
