;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 3.4: Local search - Hill Climbing and Simulated Annealing on 8-queens
;;;; State: a vector where (aref s col) = row of the queen in that column.
;;;; Cost = number of attacking pairs. Steepest-ascent hill climbing often
;;;; gets stuck; random restarts and simulated annealing do better.
;;;; Run: sbcl --script ai_hill_climbing.lisp

(defvar *seed* 12345)
(defun rnd (n)
  "Deterministic pseudo-random integer in [0, n) (linear congruential generator)."
  (setf *seed* (mod (+ (* *seed* 1103515245) 12345) 2147483648))
  (mod (floor *seed* 65536) n))
(defun rnd-float () (/ (rnd 32768) 32768.0))   ; uniform in [0, 1)

(defconstant +n+ 8)

(defun conflicts (s)
  (loop for i below +n+ sum
    (loop for j from (1+ i) below +n+
          count (or (= (aref s i) (aref s j))
                    (= (abs (- (aref s i) (aref s j))) (- j i))))))

(defun random-state-vec () (let ((s (make-array +n+))) (dotimes (i +n+ s) (setf (aref s i) (rnd +n+)))))

(defun best-neighbour (s)
  "Move one queen within its column to the position giving the lowest cost."
  (let ((best nil) (best-c most-positive-fixnum))
    (dotimes (col +n+)
      (dotimes (row +n+)
        (unless (= row (aref s col))
          (let ((n (copy-seq s)))
            (setf (aref n col) row)
            (let ((c (conflicts n)))
              (when (< c best-c) (setf best n best-c c)))))))
    (values best best-c)))

(defun hill-climb (s &optional verbose)
  (loop
    (let ((c (conflicts s)))
      (when verbose (format t "  state ~a  conflicts ~a~%" s c))
      (multiple-value-bind (n nc) (best-neighbour s)
        (if (>= nc c) (return (values s c)) (setf s n))))))

(defun random-restart (max)
  (loop for i from 1 to max
        do (multiple-value-bind (s c) (hill-climb (random-state-vec))
             (when (zerop c)
               (format t "  solved after ~a restart(s): ~a~%" i s)
               (return s)))))

(defun anneal (s)
  (let ((temp 5.0) (steps 0))
    (loop while (and (> temp 0.001) (> (conflicts s) 0)) do
      (let ((n (copy-seq s)))
        (setf (aref n (rnd +n+)) (rnd +n+))
        (let ((de (- (conflicts n) (conflicts s))))
          (when (or (<= de 0) (< (rnd-float) (exp (/ (- de) temp))))
            (setf s n))))
      (setf temp (* temp 0.995)) (incf steps))
    (values s (conflicts s) steps)))

(format t "Steepest-ascent hill climbing from one random state:~%")
(multiple-value-bind (s c) (hill-climb (random-state-vec) t)
  (format t "  stopped at ~a with ~a conflicts (~a)~%~%" s c
          (if (zerop c) "solution" "local minimum")))
(let ((ok (loop repeat 50 count (zerop (nth-value 1 (hill-climb (random-state-vec)))))))
  (format t "Success rate over 50 random starts: ~a/50~%~%" ok))
(format t "Random-restart hill climbing:~%")
(random-restart 100)
(format t "~%Simulated annealing:~%")
(multiple-value-bind (s c steps) (anneal (random-state-vec))
  (format t "  final state ~a, conflicts ~a, after ~a steps~%" s c steps))
