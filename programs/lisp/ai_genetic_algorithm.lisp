;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 5.3: Learning by Genetic Algorithm
;;;; Two problems: the textbook task "maximise f(x) = x^2 for x in 0..31"
;;;; with 5-bit chromosomes, and a 0/1 knapsack problem. Uses roulette
;;;; wheel selection, single-point crossover, bit-flip mutation and elitism.
;;;; Run: sbcl --script ai_genetic_algorithm.lisp

(defvar *seed* 2024)
(defun rnd (n)
  (setf *seed* (mod (+ (* *seed* 1103515245) 12345) 2147483648))
  (mod (floor *seed* 65536) n))
(defun rnd-float () (/ (rnd 32768) 32768.0))   ; uniform in [0, 1)

(defun random-chromosome (len) (loop repeat len collect (rnd 2)))
(defun decode (bits) (reduce (lambda (acc b) (+ (* 2 acc) b)) bits :initial-value 0))

(defun roulette (pop fits)
  (let* ((total (reduce #'+ fits)) (r (* (rnd-float) total)) (acc 0))
    (if (zerop total) (nth (rnd (length pop)) pop)
        (loop for c in pop for f in fits
              do (incf acc f)
              when (>= acc r) return c
              finally (return (car (last pop)))))))

(defun crossover (a b)
  (let ((pt (1+ (rnd (1- (length a))))))
    (values (append (subseq a 0 pt) (subseq b pt))
            (append (subseq b 0 pt) (subseq a pt)))))

(defun mutate (c rate) (mapcar (lambda (bit) (if (< (rnd-float) rate) (- 1 bit) bit)) c))

(defun ga (fitness len &key (size 8) (generations 20) (pc 0.8) (pm 0.05) show)
  (let ((pop (loop repeat size collect (random-chromosome len))) (best nil))
    (dotimes (g generations)
      (let* ((fits (mapcar fitness pop))
             (bi (position (reduce #'max fits) fits)))
        (when (or (null best) (> (nth bi fits) (funcall fitness best)))
          (setf best (nth bi pop)))
        (when show
          (format t "  gen ~2d: best ~a (fitness ~a), average ~,1f~%"
                  g (nth bi pop) (nth bi fits) (/ (reduce #'+ fits) size)))
        (let ((next (list best)))                         ; elitism
          (loop while (< (length next) size) do
            (let ((a (roulette pop fits)) (b (roulette pop fits)))
              (multiple-value-bind (c1 c2) (if (< (rnd-float) pc) (crossover a b) (values a b))
                (push (mutate c1 pm) next)
                (when (< (length next) size) (push (mutate c2 pm) next)))))
          (setf pop next))))
    best))

;;; Problem 1: maximise x^2, x = 0..31
(format t "Problem 1: maximise f(x) = x^2 with 5-bit chromosomes~%")
(let ((best (ga (lambda (c) (expt (decode c) 2)) 5 :show t :generations 10)))
  (format t "Best chromosome ~a = x ~a, f = ~a~%~%" best (decode best) (expt (decode best) 2)))

;;; Problem 2: 0/1 knapsack, capacity 15 kg
(defparameter *items* '((map 1 15) (compass 1 10) (water 6 40) (food 5 30)
                        (tent 9 45) (camera 3 20) (book 2 5) (torch 2 25)))   ; (name kg value)
(defun knapsack-fitness (c)
  (let ((w (loop for bit in c for (nil kg) in *items* sum (* bit kg)))
        (v (loop for bit in c for (nil nil val) in *items* sum (* bit val))))
    (if (> w 15) 0 v)))                                   ; overweight = infeasible
(format t "Problem 2: knapsack, capacity 15 kg, items ~a~%" (mapcar #'first *items*))
(let ((best (ga #'knapsack-fitness (length *items*) :size 20 :generations 40)))
  (format t "Best selection: ~a~%  items ~a~%  weight ~a kg, value ~a~%"
          best
          (loop for bit in best for it in *items* when (= bit 1) collect (first it))
          (loop for bit in best for (nil kg) in *items* sum (* bit kg))
          (knapsack-fitness best)))
